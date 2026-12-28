import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/workout/workout.dart';

enum SessionStatus { planned, running, finished }

/// A workout held, or to be held, with the team.
class WorkoutSession {
  /// Null until it is saved.
  final int? id;

  /// A copy, so that later changes to the plan leave the session as it was.
  final Workout workout;
  final SessionStatus status;

  /// Null when the session was started without scheduling it.
  final DateTime? plannedAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final List<int> athleteIds;
  final List<int> coachIds;
  final String note;
  final Weather? weather;

  const WorkoutSession({
    required this.workout,
    this.id,
    this.status = SessionStatus.planned,
    this.plannedAt,
    this.startedAt,
    this.finishedAt,
    this.athleteIds = const [],
    this.coachIds = const [],
    this.note = '',
    this.weather,
  });

  /// When it took place, or is going to. Only a session not saved yet can
  /// have neither time.
  DateTime? get date => startedAt ?? plannedAt;
}

/// How far a running workout got.
class WorkoutProgress {
  /// The index of the step in the expanded workout.
  final int step;

  /// The time spent in the step.
  final Duration elapsed;

  const WorkoutProgress({required this.step, required this.elapsed});
}
