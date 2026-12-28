import 'dart:async';

import 'package:evostream/data/session_repository.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_controller.dart';
import 'package:evostream/utils/integer_extension.dart';

/// Stores how far the workout of a running session got, so that it can go on
/// after the app was closed, and finishes the session at the end.
class SessionRecorder {
  SessionRecorder({
    required this.sessionId,
    required this.controller,
    required this.sessions,
  }) {
    controller.stateNotifier.addListener(_handleState);
    // The app may be closed without any notice.
    _timer = Timer.periodic(5.s, (_) {
      if (controller.running) _saveProgress();
    });
  }

  final int sessionId;
  final WorkoutController controller;
  final SessionRepository sessions;

  late final Timer _timer;
  bool _finished = false;

  /// Whether the session has ended.
  bool get finished => _finished;

  void _handleState() {
    if (controller.current is Finish) {
      finish();
    } else {
      _saveProgress();
    }
  }

  void _saveProgress() {
    if (_finished) return;
    sessions.saveProgress(sessionId, controller.progressMade);
  }

  /// Ends the session, for good: going back in the workout does not reopen
  /// it.
  Future<void> finish() async {
    if (_finished) return;
    _finished = true;
    await sessions.finish(sessionId);
  }

  /// Call it before the controller is disposed of.
  void dispose() {
    controller.stateNotifier.removeListener(_handleState);
    _timer.cancel();
    _saveProgress();
  }
}
