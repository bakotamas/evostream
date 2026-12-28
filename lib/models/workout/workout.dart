import 'package:evostream/models/trial/trial.dart';
import 'package:flutter/material.dart';

class Workout {
  /// Null until it is saved as a plan, and in the copy a session keeps.
  final int? id;
  final String name;
  final List<WorkoutPart> parts;

  const Workout({
    required this.name,
    required this.parts,
    this.id,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      name: json['name'] as String,
      parts: partsFromJson(json['parts']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'parts': [for (final part in parts) part.toJson()],
  };
}

sealed class WorkoutPart {
  /// Identifies the part within its workout.
  final int id;

  const WorkoutPart({this.id = 0});

  factory WorkoutPart.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final duration = switch (json['durationMs']) {
      final int ms => Duration(milliseconds: ms),
      _ => null,
    };
    return switch (json['type']) {
      'prepare' => Prepare(duration, id: id),
      'work' => Work(duration, id: id),
      'rest' => Rest(duration, id: id),
      'finish' => Finish(duration, id: id),
      'repetition' => RepetitionBlock(
        id: id,
        name: json['name'] as String,
        reps: json['reps'] as int,
        tempo: switch (json['tempoMs']) {
          final int ms => Duration(milliseconds: ms),
          _ => null,
        },
        note: json['note'] as String,
      ),
      'timeTrial' => TimeTrialBlock(
        id: id,
        distanceId: json['distanceId'] as int?,
        startMode: TrialStartMode.values.byName(json['startMode'] as String),
        defaultInterval: Duration(
          milliseconds: json['defaultIntervalMs'] as int,
        ),
      ),
      'group' => WorkoutPartGroup(
        id: id,
        repeat: json['repeat'] as int,
        rest: switch (json['rest']) {
          final Map<String, dynamic> rest => WorkoutPart.fromJson(rest) as Rest,
          _ => null,
        },
        children: partsFromJson(json['children']),
      ),
      final type => throw FormatException('Unknown workout part: $type'),
    };
  }

  Map<String, dynamic> toJson();
}

List<WorkoutPart> partsFromJson(dynamic json) => [
  for (final part in json as List)
    WorkoutPart.fromJson(part as Map<String, dynamic>),
];

/// A part that is a step of its own while the workout runs.
sealed class PlayablePart extends WorkoutPart {
  const PlayablePart({super.id});

  /// Null lasts until the user moves on.
  Duration? get duration;

  Color getColor();
}

sealed class SimpleWorkoutPart extends PlayablePart {
  @override
  final Duration? duration;

  const SimpleWorkoutPart(this.duration, {super.id});

  String get _type;

  SimpleWorkoutPart withDuration(Duration? duration);

  @override
  Map<String, dynamic> toJson() => {
    'type': _type,
    'id': id,
    'durationMs': duration?.inMilliseconds,
  };
}

class Rest extends SimpleWorkoutPart {
  const Rest(super.duration, {super.id});

  @override
  String get _type => 'rest';

  @override
  Color getColor() => Colors.teal.shade300;

  @override
  Rest withDuration(Duration? duration) => Rest(duration, id: id);
}

class Work extends SimpleWorkoutPart {
  const Work(super.duration, {super.id});

  @override
  String get _type => 'work';

  @override
  Color getColor() => Colors.red.shade300;

  @override
  Work withDuration(Duration? duration) => Work(duration, id: id);
}

class Prepare extends SimpleWorkoutPart {
  const Prepare(super.duration, {super.id});

  @override
  String get _type => 'prepare';

  @override
  Color getColor() => Colors.amber.shade300;

  @override
  Prepare withDuration(Duration? duration) => Prepare(duration, id: id);
}

class Finish extends SimpleWorkoutPart {
  const Finish(super.duration, {super.id});

  @override
  String get _type => 'finish';

  @override
  Color getColor() => Colors.blue.shade300;

  @override
  Finish withDuration(Duration? duration) => Finish(duration, id: id);
}

/// An exercise done [reps] times.
class RepetitionBlock extends PlayablePart {
  final String name;
  final int reps;

  /// The time for one rep. Null leaves the pace to the athlete.
  final Duration? tempo;

  /// Anything to know while doing it, such as the weight.
  final String note;

  const RepetitionBlock({
    required this.reps,
    this.name = '',
    this.tempo,
    this.note = '',
    super.id,
  });

  @override
  Duration? get duration => switch (tempo) {
    final tempo? => tempo * reps,
    null => null,
  };

  @override
  Color getColor() => Colors.purple.shade300;

  RepetitionBlock copyWith({String? name, int? reps, String? note}) {
    return RepetitionBlock(
      id: id,
      name: name ?? this.name,
      reps: reps ?? this.reps,
      tempo: tempo,
      note: note ?? this.note,
    );
  }

  RepetitionBlock withTempo(Duration? tempo) {
    return RepetitionBlock(
      id: id,
      name: name,
      reps: reps,
      tempo: tempo,
      note: note,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': 'repetition',
    'id': id,
    'name': name,
    'reps': reps,
    'tempoMs': tempo?.inMilliseconds,
    'note': note,
  };
}

/// A run on time, against each other. Lasts until the user moves on.
class TimeTrialBlock extends PlayablePart {
  /// Null leaves the distance to be picked before the start, or not at all.
  final int? distanceId;
  final TrialStartMode startMode;

  /// The time between two starts in a handicap.
  final Duration defaultInterval;

  const TimeTrialBlock({
    this.distanceId,
    this.startMode = TrialStartMode.mass,
    this.defaultInterval = const Duration(seconds: 30),
    super.id,
  });

  @override
  Duration? get duration => null;

  @override
  Color getColor() => Colors.lime.shade400;

  TimeTrialBlock copyWith({
    TrialStartMode? startMode,
    Duration? defaultInterval,
  }) {
    return TimeTrialBlock(
      id: id,
      distanceId: distanceId,
      startMode: startMode ?? this.startMode,
      defaultInterval: defaultInterval ?? this.defaultInterval,
    );
  }

  TimeTrialBlock withDistance(int? distanceId) {
    return TimeTrialBlock(
      id: id,
      distanceId: distanceId,
      startMode: startMode,
      defaultInterval: defaultInterval,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': 'timeTrial',
    'id': id,
    'distanceId': distanceId,
    'startMode': startMode.name,
    'defaultIntervalMs': defaultInterval.inMilliseconds,
  };
}

/// Runs [children] [repeat] times, with [rest] between the rounds but not
/// after the last one.
class WorkoutPartGroup extends WorkoutPart {
  final int repeat;
  final Rest? rest;
  final List<WorkoutPart> children;

  const WorkoutPartGroup({
    required this.children,
    this.repeat = 1,
    this.rest,
    super.id,
  });

  WorkoutPartGroup copyWith({
    int? repeat,
    List<WorkoutPart>? children,
  }) {
    return WorkoutPartGroup(
      id: id,
      repeat: repeat ?? this.repeat,
      rest: rest,
      children: children ?? this.children,
    );
  }

  WorkoutPartGroup withRest(Rest? rest) {
    return WorkoutPartGroup(
      id: id,
      repeat: repeat,
      rest: rest,
      children: children,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': 'group',
    'id': id,
    'repeat': repeat,
    'rest': rest?.toJson(),
    'children': [for (final child in children) child.toJson()],
  };
}
