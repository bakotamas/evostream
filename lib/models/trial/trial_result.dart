import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';

/// What an athlete achieved in a run of a time trial.
class TrialResult {
  /// When the run started, not the athlete.
  final DateTime startedAt;

  /// As it was at the run.
  final TrialDistance? distance;

  /// Everyone in the boat, the athlete too, by name.
  final List<Person> crew;

  /// From their own start, null without a result.
  final Duration? time;
  final TrialEntryStatus status;

  const TrialResult({
    required this.startedAt,
    required this.distance,
    required this.crew,
    required this.time,
    required this.status,
  });
}
