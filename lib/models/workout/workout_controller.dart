import 'dart:async';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_step.dart';
import 'package:evostream/services/sound_service.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:splice_ui/splice_ui.dart';

class WorkoutController {
  final Workout workout;
  final SoundService _sounds;

  /// Starts from [progress], or from the first step without it.
  WorkoutController({
    required this.workout,
    WorkoutProgress? progress,
    SoundService? sounds,
  }) : _sounds = sounds ?? SoundService(),
       _index = progress?.step ?? 0,
       currentElapsed = progress?.elapsed ?? Duration.zero {
    _lastRep = currentRep ?? 1;
  }

  late final List<WorkoutStep> steps = expandParts(workout.parts);

  WorkoutProgress get progressMade =>
      WorkoutProgress(step: _index, elapsed: currentElapsed);

  late final Duration workoutDuration = steps.fold(
    Duration.zero,
    (total, step) => total + (step.part.duration ?? Duration.zero),
  );

  int _index;

  WorkoutStep? get currentStep => steps.elementAtOrNull(_index);
  PlayablePart? get current => currentStep?.part;

  /// The rounds the current step is in, from the outermost group inwards.
  List<WorkoutRound> get path => currentStep?.path ?? const [];

  /// How many times the current part came before in the workout.
  int get occurrence =>
      steps.take(_index).where((step) => step.part.id == current?.id).length;

  Timer? _timer;
  DateTime? _lastTick;
  int? _lastBeepSecond;
  late int _lastRep;

  Duration currentElapsed;

  /// The rep being done, from 1, when the current part sets the tempo.
  int? get currentRep => switch (current) {
    RepetitionBlock(:final tempo?) =>
      currentElapsed.inMilliseconds ~/ tempo.inMilliseconds + 1,
    _ => null,
  };

  final tickNotifier = SignalNotifier();
  final stateNotifier = SignalNotifier();

  bool running = false;

  void play() {
    if (running) return;

    running = true;
    _lastTick = clock.now();
    _timer ??= Timer.periodic(40.ms, _tick);

    stateNotifier.signal();
  }

  void pause() {
    running = false;

    stateNotifier.signal();
  }

  /// Back to the start, paused.
  void stop() {
    running = false;
    _timer?.cancel();
    _timer = null;
    _index = 0;
    currentElapsed = Duration.zero;
    _lastTick = null;
    _lastBeepSecond = null;
    _lastRep = 1;

    stateNotifier.signal();
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    tickNotifier.dispose();
    stateNotifier.dispose();
  }

  void _tick(_) {
    if (!running) return;

    final now = clock.now();
    currentElapsed += now.difference(_lastTick ?? now);
    _lastTick = now;

    _advanceElapsed();
    if (!running) return;

    final rep = currentRep;
    final duration = current?.duration;
    if (rep != null) {
      if (rep != _lastRep) {
        _lastRep = rep;
        _sounds.beep();
      }
    } else if (duration != null) {
      final secondsLeft = (duration - currentElapsed).inSeconds;
      if (secondsLeft <= 2 && _lastBeepSecond != secondsLeft) {
        _lastBeepSecond = secondsLeft;
        _sounds.beep();
      }
    }

    tickNotifier.signal();
  }

  /// Moves past the steps whose time is up. The time run over counts towards
  /// the next step, so the workout keeps to the clock.
  void _advanceElapsed() {
    var index = _index;
    var elapsed = currentElapsed;
    while (index < steps.length) {
      final duration = steps[index].part.duration;
      if (duration == null || elapsed < duration) break;
      elapsed -= duration;
      index++;
    }
    if (index != _index) _goTo(index, elapsed: elapsed);
  }

  void next() => _goTo(_index + 1);

  void previous() => _goTo(_index - 1);

  /// Jumps to the first occurrence of [part].
  void move(PlayablePart part) {
    _goTo(steps.indexWhere((step) => step.part.id == part.id));
  }

  void _goTo(int index, {Duration elapsed = Duration.zero}) {
    if (index < 0 || index >= steps.length) {
      stop();
      return;
    }

    _index = index;
    currentElapsed = elapsed;
    _lastBeepSecond = null;
    _lastRep = currentRep ?? 1;

    stateNotifier.signal();

    switch (steps[index].part) {
      case Work _ || RepetitionBlock _:
        _sounds.startBeep();
      case Rest _:
        _sounds.endBeep();
      case Finish _:
        _sounds.finishBeep();
      case TimeTrialBlock _:
        // Not a start yet, only the end of what was before.
        _sounds.beep();
      case Prepare _:
        break;
    }
  }

  /// Moves to the next round of [group], at the same part and time in it, or
  /// to the start of the round with [reset].
  void nextRound(WorkoutPartGroup group, {bool reset = false}) {
    _changeRound(group, 1, reset);
  }

  /// Like [nextRound], one round back.
  void previousRound(WorkoutPartGroup group, {bool reset = false}) {
    _changeRound(group, -1, reset);
  }

  void _changeRound(WorkoutPartGroup group, int by, bool reset) {
    final depth = path.indexWhere((round) => round.group.id == group.id);
    if (depth == -1) return;

    final round = path[depth].index + by;
    if (round < 0 || round >= group.repeat) return;

    final stepsPerRound =
        countSteps(group.children) + (group.rest == null ? 0 : 1);
    final target = _index + by * stepsPerRound;

    // The last round has no rest after it, so there may be no same part.
    if (!reset && steps.elementAtOrNull(target)?.part.id == current?.id) {
      _index = target;
      stateNotifier.signal();
      return;
    }

    var roundStart = _index;
    while (roundStart > 0 && _inSameRound(roundStart - 1, depth)) {
      roundStart--;
    }
    _goTo(roundStart + by * stepsPerRound);
  }

  /// Whether the step at [index] is in the same round as the current one, of
  /// the group at [depth] and of those around it.
  bool _inSameRound(int index, int depth) {
    final other = steps[index].path;
    if (other.length <= depth) return false;
    for (var i = 0; i <= depth; i++) {
      if (other[i].group.id != path[i].group.id ||
          other[i].index != path[i].index) {
        return false;
      }
    }
    return true;
  }

  double get progress {
    final duration = current?.duration;
    if (duration == null || duration == Duration.zero) return 0;
    return currentElapsed.inMilliseconds / duration.inMilliseconds;
  }
}
