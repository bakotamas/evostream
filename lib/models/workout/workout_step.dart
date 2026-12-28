import 'package:evostream/models/workout/workout.dart';

/// One round of a group: [index] counts from 0.
class WorkoutRound {
  final WorkoutPartGroup group;
  final int index;

  const WorkoutRound(this.group, this.index);
}

/// One item of a workout played from start to end, with the rounds it is in,
/// from the outermost group to the innermost.
class WorkoutStep {
  final SimpleWorkoutPart part;
  final List<WorkoutRound> path;

  const WorkoutStep(this.part, this.path);
}

/// Lays the repeated groups of [parts] out one after the other.
List<WorkoutStep> expandParts(
  List<WorkoutPart> parts, [
  List<WorkoutRound> path = const [],
]) {
  final steps = <WorkoutStep>[];
  for (final part in parts) {
    switch (part) {
      case SimpleWorkoutPart _:
        steps.add(WorkoutStep(part, path));
      case WorkoutPartGroup(:final repeat, :final rest, :final children):
        if (countSteps(children) == 0) continue;
        for (var i = 0; i < repeat; i++) {
          final roundPath = [...path, WorkoutRound(part, i)];
          steps.addAll(expandParts(children, roundPath));
          if (rest != null && i < repeat - 1) {
            steps.add(WorkoutStep(rest, roundPath));
          }
        }
    }
  }
  return steps;
}

/// The number of steps [expandParts] gives, without building them.
int countSteps(List<WorkoutPart> parts) {
  var count = 0;
  for (final part in parts) {
    switch (part) {
      case SimpleWorkoutPart _:
        count++;
      case WorkoutPartGroup(:final repeat, :final rest, :final children):
        final perRound = countSteps(children);
        if (perRound == 0) continue;
        count += perRound * repeat + (rest == null ? 0 : repeat - 1);
    }
  }
  return count;
}
