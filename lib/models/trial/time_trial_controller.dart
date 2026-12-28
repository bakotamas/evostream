import 'dart:async';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/services/sound_service.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:splice_ui/splice_ui.dart';

/// Sets a run of a time trial up, then measures it.
class TimeTrialController {
  /// Goes on with the measuring if [run] was started already.
  TimeTrialController({
    required this.run,
    required this.onChanged,
    SoundService? sounds,
  }) : _sounds = sounds ?? SoundService() {
    if (run.startedAt case final startedAt?) {
      _setElapsed(clock.now().difference(startedAt));
      _lastTick = elapsed;
    }
    _done.addAll([
      ...run.entries
          .where((entry) => entry.finish != null)
          .sortedBy((entry) => entry.finish!),
      ...run.entries.where((entry) => entry.status != .ok),
    ]);
    _updateTimer();
  }

  /// The time from the tap on start to the start itself.
  static final countdown = 5.s;

  final TrialRun run;

  /// Called after each change of [run], to save it.
  final void Function(TrialRun run) onChanged;
  final SoundService _sounds;

  final tickNotifier = SignalNotifier();
  final stateNotifier = SignalNotifier();

  /// Runs at a steady rate, whatever happens to the time of the device.
  final _stopwatch = clock.stopwatch();

  /// What [elapsed] was when [_stopwatch] started.
  Duration _base = Duration.zero;
  Timer? _timer;
  Duration _lastTick = Duration.zero;

  /// The entry of each finish and mark, the latest last, to undo in reverse.
  final _done = <TrialEntry>[];

  /// The time since the start of the run, negative during the countdown.
  Duration get elapsed => _base + _stopwatch.elapsed;

  bool get isStarted => run.startedAt != null;
  bool get isMeasuring => isStarted && !run.isOver;
  bool get canUndo => _done.isNotEmpty;

  /// Whether the time of [entry] is going.
  bool isRunning(TrialEntry entry) =>
      isStarted && !entry.isDone && elapsed >= run.offsetOf(entry);

  void _setElapsed(Duration elapsed) {
    _base = elapsed;
    _stopwatch
      ..reset()
      ..start();
  }

  void _changed() {
    _updateTimer();
    onChanged(run);
    stateNotifier.signal();
  }

  void _updateTimer() {
    if (isMeasuring) {
      _timer ??= Timer.periodic(40.ms, _tick);
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _tick(_) {
    final now = elapsed;
    _signalStarts(_lastTick, now);
    _lastTick = now;
    tickNotifier.signal();
  }

  /// Beeps three times before each start, and at the start itself, when it
  /// falls between two ticks.
  void _signalStarts(Duration from, Duration to) {
    // The ticks were held back: it is too late to signal.
    if (to - from > 1.s) return;

    int? secondsLeft;
    for (final (index, offset) in run.offsets.indexed) {
      if (run.entries[index].status == .didNotStart) continue;
      for (var seconds = 3; seconds >= 0; seconds--) {
        final at = offset - seconds.s;
        if (from < at && at <= to && seconds < (secondsLeft ?? 4)) {
          secondsLeft = seconds;
        }
      }
    }
    if (secondsLeft == null) return;
    secondsLeft == 0 ? _sounds.goBeep() : _sounds.beep();
  }

  /// Catches up with the time spent asleep, which the stopwatch misses on
  /// some devices. Call it when the app is back in the foreground.
  void resync() {
    final startedAt = run.startedAt;
    if (startedAt == null) return;
    final sinceStart = clock.now().difference(startedAt);
    if (sinceStart - elapsed > 500.ms) _setElapsed(sinceStart);
  }

  void start() {
    run.startedAt = clock.now().add(countdown);
    _setElapsed(-countdown);
    _lastTick = elapsed;
    _changed();
  }

  /// Back to before the start, dropping every time.
  void reset() {
    run.startedAt = null;
    for (final entry in run.entries) {
      entry
        ..finish = null
        ..status = .ok;
    }
    _done.clear();
    _changed();
  }

  /// Stops the time of [entry], if it is running.
  void stop(TrialEntry entry) {
    final now = elapsed.inMilliseconds.ms;
    if (!isRunning(entry)) return;
    entry.finish = now;
    _done.add(entry);
    _changed();
  }

  void mark(TrialEntry entry, TrialEntryStatus status) {
    entry.status = status;
    _done.add(entry);
    _changed();
  }

  /// Takes the last change of [entry] back: first its mark, then its finish,
  /// after which its time goes on as if it had never stopped.
  void undo(TrialEntry entry) {
    if (entry.status != .ok) {
      entry.status = .ok;
    } else {
      entry.finish = null;
    }
    _done.removeAt(_done.lastIndexOf(entry));
    _changed();
  }

  void undoLast() => undo(_done.last);

  void setDistance(TrialDistance? distance) {
    run.distance = distance;
    _changed();
  }

  void setStartMode(TrialStartMode mode) {
    run.startMode = mode;
    _changed();
  }

  void setDefaultInterval(Duration interval) {
    run.defaultInterval = interval;
    _changed();
  }

  /// Null goes back to the default interval.
  void setGap(TrialEntry entry, Duration? gap) {
    entry.gap = gap;
    _changed();
  }

  /// Entries keep their own gaps when they are moved.
  void move(int from, int to) {
    run.entries.insert(to, run.entries.removeAt(from));
    _changed();
  }

  /// Puts the athletes of [others] in the boat of [entry].
  void join(TrialEntry entry, List<TrialEntry> others) {
    entry.athleteIds = [
      ...entry.athleteIds,
      for (final other in others) ...other.athleteIds,
    ];
    run.entries.removeWhere(others.contains);
    _changed();
  }

  /// Gives everyone in [entry] a boat of their own, one after the other.
  void split(TrialEntry entry) {
    final [first, ...others] = entry.athleteIds;
    entry.athleteIds = [first];
    run.entries.insertAll(run.entries.indexOf(entry) + 1, [
      for (final id in others) TrialEntry(athleteIds: [id]),
    ]);
    _changed();
  }

  /// Takes over a change of who is there. Once started, the run stays as it
  /// is.
  void setAthletes(List<int> athleteIds) {
    if (isStarted) return;
    run.setAthletes(athleteIds);
    _changed();
  }

  void dispose() {
    _timer?.cancel();
    tickNotifier.dispose();
    stateNotifier.dispose();
  }
}
