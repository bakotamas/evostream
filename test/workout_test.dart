import 'dart:convert';

import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_controller.dart';
import 'package:evostream/models/workout/workout_step.dart';
import 'package:evostream/services/sound_service.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

class SilentSounds implements SoundService {
  final played = <String>[];

  @override
  Future<void> beep() async => played.add('beep');

  @override
  Future<void> startBeep() async => played.add('start');

  @override
  Future<void> endBeep() async => played.add('end');

  @override
  Future<void> finishBeep() async => played.add('finish');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 2 × (work, 3 × (work, rest between), rest between)
final nested = Workout(
  name: 'Nested',
  parts: [
    Prepare(5.s, id: 1),
    WorkoutPartGroup(
      id: 2,
      repeat: 2,
      rest: Rest(60.s, id: 3),
      children: [
        Work(30.s, id: 4),
        WorkoutPartGroup(
          id: 5,
          repeat: 3,
          rest: Rest(10.s, id: 6),
          children: [Work(20.s, id: 7)],
        ),
      ],
    ),
    const Finish(null, id: 8),
  ],
);

/// 4 × (10 bench presses, rest between), the reps [tempo] apart.
Workout benchPress({Duration? tempo}) => Workout(
  name: 'Bench press',
  parts: [
    WorkoutPartGroup(
      id: 1,
      repeat: 4,
      rest: Rest(90.s, id: 2),
      children: [
        RepetitionBlock(
          id: 3,
          name: 'Bench press',
          reps: 10,
          tempo: tempo,
          note: '60 kg',
        ),
      ],
    ),
    const Finish(null, id: 4),
  ],
);

void main() {
  late SilentSounds sounds;

  WorkoutController controllerOf(Workout workout) {
    sounds = SilentSounds();
    return WorkoutController(workout: workout, sounds: sounds);
  }

  List<int> rounds(WorkoutController c) => [for (final r in c.path) r.index];

  group('expandParts', () {
    test('rests between the rounds, not after the last', () {
      final steps = expandParts(nested.parts);
      expect(
        [for (final step in steps) step.part.id],
        [1, 4, 7, 6, 7, 6, 7, 3, 4, 7, 6, 7, 6, 7, 8],
      );
      expect(countSteps(nested.parts), steps.length);
    });

    test('skips a group with nothing to do', () {
      final parts = [
        WorkoutPartGroup(
          repeat: 5,
          rest: Rest(10.s),
          children: const [WorkoutPartGroup(repeat: 3, children: [])],
        ),
      ];
      expect(expandParts(parts), isEmpty);
      expect(countSteps(parts), 0);
    });
  });

  test('JSON round trip', () {
    final json = jsonDecode(jsonEncode(nested)) as Map<String, dynamic>;
    final copy = Workout.fromJson(json);
    expect(jsonEncode(copy), jsonEncode(nested));
    expect(countSteps(copy.parts), countSteps(nested.parts));
  });

  test('JSON round trip of a repetition block', () {
    for (final tempo in [null, 3.s]) {
      final workout = benchPress(tempo: tempo);
      final json = jsonDecode(jsonEncode(workout)) as Map<String, dynamic>;
      final group = Workout.fromJson(json).parts.first as WorkoutPartGroup;
      final block = group.children.single as RepetitionBlock;
      expect(block.name, 'Bench press');
      expect(block.reps, 10);
      expect(block.tempo, tempo);
      expect(block.note, '60 kg');
    }
  });

  test('total time multiplies through nested groups', () {
    // 5 + 2 × (30 + 3 × 20 + 2 × 10) + 60
    expect(controllerOf(nested).workoutDuration, 285.s);
  });

  test('next and previous mirror each other', () {
    final c = controllerOf(nested);
    final forward = <(int, String)>[];
    for (var i = 0; i < c.steps.length; i++) {
      forward.add((c.current!.id, '${rounds(c)}'));
      if (i < c.steps.length - 1) c.next();
    }
    final backward = <(int, String)>[];
    for (var i = 0; i < c.steps.length; i++) {
      backward.add((c.current!.id, '${rounds(c)}'));
      if (i < c.steps.length - 1) c.previous();
    }
    expect(backward, forward.reversed);
  });

  test('moving past either end goes back to the start, paused', () {
    final c = controllerOf(nested)..previous();
    expect(c.current!.id, 1);
    c.move(const Finish(null, id: 8));
    expect(c.current!.id, 8);
    c.next();
    expect(c.current!.id, 1);
    expect(c.running, isFalse);
  });

  group('changing rounds', () {
    const inner = WorkoutPartGroup(id: 5, children: []);
    WorkoutPartGroup outerOf(WorkoutController c) =>
        c.workout.parts[1] as WorkoutPartGroup;
    WorkoutPartGroup innerOf(WorkoutController c) =>
        outerOf(c).children[1] as WorkoutPartGroup;

    test('keeps the part and the time in it', () {
      final c = controllerOf(nested)
        ..move(const Work(null, id: 7))
        ..currentElapsed = 7.s
        ..nextRound(outerOf(controllerOf(nested)));
      expect(c.current!.id, 7);
      expect(rounds(c), [1, 0]);
      expect(c.currentElapsed, 7.s);
      c.previousRound(outerOf(c));
      expect(rounds(c), [0, 0]);
    });

    test('with reset goes to the start of the round', () {
      final c = controllerOf(nested)
        ..move(const Work(null, id: 7))
        ..next()
        ..next();
      expect(rounds(c), [0, 1]);
      c.nextRound(outerOf(c), reset: true);
      expect((c.current!.id, '${rounds(c)}'), (4, '[1]'));
      c
        ..next()
        ..next()
        ..next()
        ..previousRound(innerOf(c), reset: true);
      expect((c.current!.id, '${rounds(c)}'), (7, '[1, 0]'));
      c.previousRound(outerOf(c), reset: true);
      expect((c.current!.id, '${rounds(c)}'), (4, '[0]'));
    });

    test('from a rest the last round lacks, starts that round', () {
      final c = controllerOf(nested)
        ..move(const Rest(null, id: 6))
        ..next()
        ..next();
      expect((c.current!.id, '${rounds(c)}'), (6, '[0, 1]'));
      c.nextRound(innerOf(c));
      expect((c.current!.id, '${rounds(c)}'), (7, '[0, 2]'));
    });

    test('stops at the first and the last round', () {
      final c = controllerOf(nested)..move(const Work(null, id: 7));
      final group = innerOf(c);
      c.previousRound(group);
      expect('${rounds(c)}', '[0, 0]');
      c
        ..nextRound(group)
        ..nextRound(group)
        ..nextRound(group);
      expect('${rounds(c)}', '[0, 2]');
    });

    test('of a group not running does nothing', () {
      final c = controllerOf(nested)..nextRound(inner);
      expect(c.current!.id, 1);
    });
  });

  group('repetition block', () {
    test('without a tempo waits for the user', () {
      fakeAsync((async) {
        final c = controllerOf(benchPress())..play();
        async.elapse(300.s);
        expect(c.current!.id, 3);
        expect(c.currentRep, isNull);
        expect(sounds.played, isEmpty);
        c.next();
        expect(c.current!.id, 2);
        async.elapse(90.s + 40.ms);
        expect(c.current!.id, 3);
        expect(rounds(c), [1]);
        c.dispose();
      });
    });

    test('with a tempo beeps for each rep, then moves on', () {
      fakeAsync((async) {
        final c = controllerOf(benchPress(tempo: 3.s))..play();
        // 4 × 10 × 3 + 3 × 90
        expect(c.workoutDuration, 390.s);
        async.elapse(2.s);
        expect(c.currentRep, 1);
        expect(sounds.played, isEmpty);
        async.elapse(26.s);
        expect(c.currentRep, 10);
        expect(sounds.played, List.filled(9, 'beep'));
        async.elapse(2.s + 40.ms);
        // The start of the rest marks the last rep.
        expect(c.current!.id, 2);
        expect(sounds.played, [...List.filled(9, 'beep'), 'end']);
        c.dispose();
      });
    });

    test('with a tempo can be left early and starts over', () {
      fakeAsync((async) {
        final c = controllerOf(benchPress(tempo: 3.s))..play();
        async.elapse(10.s);
        expect(c.currentRep, 4);
        c
          ..next()
          ..next();
        sounds.played.clear();
        expect(c.currentRep, 1);
        async.elapse(1.s);
        expect(sounds.played, isEmpty);
        c.dispose();
      });
    });
  });

  group('running', () {
    test('keeps to the clock through the steps', () {
      fakeAsync((async) {
        final c = controllerOf(nested)..play();
        // The ticks do not fall on whole seconds: no time may get lost.
        async.elapse(285.s - 1.s);
        expect(c.current!.id, 7);
        expect(rounds(c), [1, 2]);
        expect(c.currentElapsed.inMilliseconds, closeTo(19000, 40));
        async.elapse(1.s + 40.ms);
        expect(c.current!.id, 8);
        c.dispose();
      });
    });

    test('catches up when the ticks were held back', () {
      fakeAsync((async) {
        final c = controllerOf(nested)..play();
        async
          ..elapseBlocking(5.s + 30.s + 25.s)
          ..elapse(40.ms);
        expect(c.current!.id, 6);
        expect(c.currentElapsed.inMilliseconds, closeTo(5000, 80));
        // Only the step it lands on is announced.
        expect(sounds.played, ['end']);
        c.dispose();
      });
    });

    test('pausing stops the time', () {
      fakeAsync((async) {
        final c = controllerOf(nested)..play();
        async.elapse(2.s);
        c.pause();
        async.elapse(60.s);
        expect(c.currentElapsed, 2.s);
        c.play();
        async.elapse(1.s);
        expect(c.currentElapsed.inMilliseconds, closeTo(3000, 40));
        c.dispose();
      });
    });

    test('beeps in the last three seconds', () {
      fakeAsync((async) {
        final c = controllerOf(nested)..play();
        async.elapse(5.s + 40.ms);
        expect(sounds.played, ['beep', 'beep', 'beep', 'start']);
        c.dispose();
      });
    });
  });
}
