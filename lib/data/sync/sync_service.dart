import 'dart:async';
import 'dart:math';

import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/data/sync/server_user.dart';
import 'package:evostream/data/sync/sync_record.dart';
import 'package:evostream/data/sync/sync_store.dart';
import 'package:flutter/foundation.dart';

/// Keeps the database and the server of the team the same, in the
/// background. Tells its listeners when how it stands changes.
class SyncService extends ChangeNotifier {
  SyncService({
    required this.store,
    required this.user,
    required this.client,
    required this._online,
  }) {
    _online.addListener(_handleOnline);
    _changes = store.changes.listen((_) => _handleChange());
    unawaited(sync());
  }

  final SyncStore store;
  final ServerUser user;

  /// Whether the device has a connection. That does not mean yet that the
  /// server can be reached.
  final ValueListenable<bool> _online;

  final ServerClient client;

  late final StreamSubscription<void> _changes;
  Timer? _timer;
  Future<void>? _current;
  int _failures = 0;
  bool _stopped = false;

  /// Lets the changes made in a row go together.
  static const _saveDelay = Duration(seconds: 3);
  static const _firstRetry = Duration(seconds: 10);
  static const _longestRetry = Duration(minutes: 5);

  /// The code of an error for records the server did not take.
  static const rejected = 'rejected';

  bool get isOnline => _online.value;

  bool get isRunning => _current != null;

  /// How many records wait for upload.
  int get pending => _pending;
  int _pending = 0;

  /// Why the last sync failed, as a [ServerException.code]. Null when it did
  /// not.
  String? get error => _error;
  String? _error;

  /// Syncs now, or waits for the one that is running. Never throws, see
  /// [error].
  Future<void> sync() {
    if (_stopped) return Future.value();
    return _current ??= _run();
  }

  Future<void> _run() async {
    _timer?.cancel();
    // Not to notify while the widget that asked for it is being built.
    await null;
    _notify();
    try {
      // More than once only when others changed the same records.
      var results = (conflict: true, rejected: false);
      for (var i = 0; i < 5 && results.conflict && !_stopped; i++) {
        results = await _push();
        await _pull();
      }
      _error = results.rejected ? rejected : null;
    } on ServerException catch (e) {
      _error = e.code;
    } catch (e, stackTrace) {
      _error = 'unexpected';
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: stackTrace),
      );
    }
    if (!_stopped) _pending = await store.countPending();
    _current = null;
    if (_stopped) return;
    if (_error != null) {
      _retryLater();
    } else {
      _failures = 0;
      // Changed while it was running.
      if (_pending > 0) _schedule(_saveDelay);
    }
    _notify();
  }

  /// Uploads what is waiting. Tells if any of it was changed by others, those
  /// are merged when the changes of the others are downloaded, and if any was
  /// not taken by the server.
  Future<({bool conflict, bool rejected})> _push() async {
    final pending = await store.pending();
    var hadConflicts = false;
    var hadErrors = false;
    for (var i = 0; i < pending.length; i += SyncStore.pageSize) {
      if (_stopped) break;
      final page = pending.sublist(
        i,
        min(i + SyncStore.pageSize, pending.length),
      );
      final response = await client.post('sync/push', {
        'records': [for (final item in page) item.record.toJson()],
      });
      final results = (response['results'] as List)
          .cast<Map<String, dynamic>>();
      for (final (index, result) in results.indexed) {
        if (result.containsKey('conflict')) {
          hadConflicts = true;
        } else if (result.containsKey('error')) {
          hadErrors = true;
          final record = page[index].record;
          debugPrint('Not taken: ${record.type} ${record.uuid} $result');
        } else {
          await store.markUploaded(page[index], result['rev'] as int?);
        }
      }
    }
    return (conflict: hadConflicts, rejected: hadErrors);
  }

  Future<void> _pull() async {
    final records = <SyncRecord>[];
    var rev = await store.rev;
    bool more;
    do {
      if (_stopped) return;
      final page = await client.get('sync/pull', {'since': '$rev'});
      records.addAll([
        for (final json
            in (page['records'] as List).cast<Map<String, dynamic>>())
          SyncRecord.fromJson(json),
      ]);
      rev = page['rev'] as int;
      more = page['more'] as bool;
    } while (more);
    if (records.isNotEmpty) await store.applyAll(records, rev);
  }

  void _handleOnline() {
    if (isOnline) {
      _failures = 0;
      unawaited(sync());
    } else {
      _timer?.cancel();
      _notify();
    }
  }

  Future<void> _handleChange() async {
    final pending = await store.countPending();
    if (_stopped) return;
    if (pending != _pending) {
      _pending = pending;
      _notify();
    }
    // The end of the one that is running looks for what came meanwhile.
    if (pending > 0 && !isRunning) _schedule(_saveDelay);
  }

  void _retryLater() {
    final delay = _firstRetry * pow(2, min(_failures, 10));
    _failures++;
    _schedule(delay < _longestRetry ? delay : _longestRetry);
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    // Trying again would not help until then.
    if (!isOnline || _error == ServerException.unauthorized) return;
    _timer = Timer(delay, sync);
  }

  void _notify() {
    if (!_stopped) notifyListeners();
  }

  /// Ends it for good, once what is running is over.
  Future<void> stop() async {
    _stopped = true;
    _timer?.cancel();
    _online.removeListener(_handleOnline);
    unawaited(_changes.cancel());
    await _current;
  }
}
