import 'dart:async';

import 'package:drift/drift.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/data/sync/server_user.dart';
import 'package:evostream/data/sync/sync_service.dart';
import 'package:evostream/data/sync/sync_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// A login that is not in use yet.
class SignIn {
  const SignIn({required this.client, required this.user});

  /// Has the token of the login.
  final ServerClient client;
  final ServerUser user;
}

/// Opens the data of the app, and replaces it when the app joins a team or
/// leaves it. Tells its listeners then.
///
/// Without a team the [_local] database is in use. The data of a team is in
/// whichever database has the connection: in the [_team] one, or in the
/// [_local] one if what was in that was taken into the team.
class DataHost extends ChangeNotifier {
  DataHost._(this._local, this._team, this._online, this._http);

  static Future<DataHost> open({
    required AppDatabase local,
    required AppDatabase team,
    required ValueListenable<bool> online,
    http.Client? httpClient,
  }) async {
    final host = DataHost._(local, team, online, httpClient ?? http.Client());
    await host._load();
    return host;
  }

  final AppDatabase _local;
  final AppDatabase _team;
  final ValueListenable<bool> _online;
  final http.Client _http;

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'token';

  AppData get data => _data;
  late AppData _data;

  /// The database in use.
  late AppDatabase _current;

  Future<void> _load() async {
    for (final db in [_local, _team]) {
      final row = await db.select(db.connections).getSingleOrNull();
      if (row == null) continue;
      _use(
        db,
        SignIn(
          client: ServerClient(
            Uri.parse(row.server),
            http: _http,
            token: await _readToken(),
          ),
          user: ServerUser.fromJson(row.user),
        ),
      );
      return;
    }
    _use(_local, null);
  }

  Future<String?> _readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } on PlatformException {
      // Its key is lost, such as after moving to a new phone. A login makes
      // a new one.
      return null;
    }
  }

  void _use(AppDatabase db, SignIn? signIn) {
    _current = db;
    _data = AppData(
      db,
      sync: signIn == null
          ? null
          : SyncService(
              store: SyncStore(db),
              user: signIn.user,
              client: signIn.client,
              online: _online,
            ),
    );
    notifyListeners();
  }

  /// Logs in to [server], or makes an account there with an invite [code].
  Future<SignIn> signIn({
    required Uri server,
    required String username,
    required String password,
    String? code,
  }) async {
    final client = ServerClient(server, http: _http);
    await client.check();
    final response = await client.post(code == null ? 'login' : 'join', {
      'code': ?code,
      'username': username,
      'password': password,
      'device': _deviceName,
    });
    return SignIn(
      client: client.withToken(response['token'] as String),
      user: ServerUser.fromJson(response['user'] as Map<String, dynamic>),
    );
  }

  static String get _deviceName => switch (defaultTargetPlatform) {
    .android => 'Android',
    .iOS => 'iPhone / iPad',
    .macOS => 'Mac',
    .windows => 'Windows',
    .linux || .fuchsia => 'Linux',
  };

  /// Starts to use the team of [signIn]. What is on the device is uploaded to
  /// it, or with [keepApart] is left as it is until the app leaves the team.
  Future<void> connect(SignIn signIn, {required bool keepApart}) async {
    final db = keepApart ? _team : _local;
    await _storage.write(key: _tokenKey, value: signIn.client.token);
    await db
        .into(db.connections)
        .insert(
          ConnectionsCompanion.insert(
            server: signIn.client.server.toString(),
            user: signIn.user.toJson(),
          ),
        );
    _use(db, signIn);
  }

  /// Goes on with the team after a new login of the same person.
  Future<void> reconnect(SignIn signIn) async {
    await _storage.write(key: _tokenKey, value: signIn.client.token);
    await _current
        .update(_current.connections)
        .write(ConnectionsCompanion(user: Value(signIn.user.toJson())));
    await _data.sync!.stop();
    _use(_current, signIn);
  }

  /// Leaves the team, and deletes its data from the device.
  Future<void> disconnect() async {
    final sync = _data.sync!;
    final db = _current;
    await sync.stop();
    await cancel(sync.client);
    await _storage.delete(key: _tokenKey);
    await db.wipe();
    _use(_local, null);
  }

  /// Ends the login of [client], if the server can be reached.
  Future<void> cancel(ServerClient client) async {
    try {
      await client.post('logout');
    } on ServerException {
      // The token is forgotten here, and nobody else has it.
    }
  }
}
