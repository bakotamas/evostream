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
  final PlayablePart part;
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
      case PlayablePart _:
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
      case PlayablePart _:
        count++;
      case WorkoutPartGroup(:final repeat, :final rest, :final children):
        final perRound = countSteps(children);
        if (perRound == 0) continue;
        count += perRound * repeat + (rest == null ? 0 : repeat - 1);
    }
  }
  return count;
}

/// How long [parts] take in all, or null when it is up to the athletes: some
/// part, other than the finish, lasts until the user moves on.
Duration? totalDuration(List<WorkoutPart> parts) {
  var total = Duration.zero;
  for (final part in parts) {
    switch (part) {
      case Finish(duration: null):
        break;
      case PlayablePart(:final duration):
        if (duration == null) return null;
        total += duration;
      case WorkoutPartGroup(:final repeat, :final rest, :final children):
        if (countSteps(children) == 0) continue;
        final round = totalDuration(children);
        if (round == null) return null;
        total += round * repeat;
        if (rest != null && repeat > 1) {
          final duration = rest.duration;
          if (duration == null) return null;
          total += duration * (repeat - 1);
        }
    }
  }
  return total;
}
