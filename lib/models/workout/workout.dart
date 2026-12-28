import 'package:flutter/material.dart';

class Workout {
  final String name;
  final List<WorkoutPart> parts;

  const Workout({
    required this.name,
    required this.parts,
  });

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      name: json['name'] as String,
      parts: _partsFromJson(json['parts']),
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
      'group' => WorkoutPartGroup(
        id: id,
        repeat: json['repeat'] as int,
        rest: switch (json['rest']) {
          final Map<String, dynamic> rest => WorkoutPart.fromJson(rest) as Rest,
          _ => null,
        },
        children: _partsFromJson(json['children']),
      ),
      final type => throw FormatException('Unknown workout part: $type'),
    };
  }

  Map<String, dynamic> toJson();
}

List<WorkoutPart> _partsFromJson(dynamic json) => [
  for (final part in json as List)
    WorkoutPart.fromJson(part as Map<String, dynamic>),
];

sealed class SimpleWorkoutPart extends WorkoutPart {
  /// Null lasts until the user moves on.
  final Duration? duration;

  const SimpleWorkoutPart(this.duration, {super.id});

  String get _type;

  Color getColor();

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
