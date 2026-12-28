import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:evostream/models/trial/time_trial_controller.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_controller.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'silent_sounds.dart';

/// One athlete to a boat, with the ids 1, 2, 3 and 4.
TrialRun runOf({
  TrialStartMode startMode = .mass,
  Map<int, Duration> gaps = const {},
  DateTime? startedAt,
}) => TrialRun(
  partId: 1,
  round: 0,
  startMode: startMode,
  defaultInterval: 30.s,
  startedAt: startedAt,
  entries: [
    for (var id = 1; id <= 4; id++) TrialEntry(athleteIds: [id], gap: gaps[id]),
  ],
);

void main() {
  late SilentSounds sounds;
  late int changes;

  setUp(() {
    sounds = SilentSounds();
    changes = 0;
  });

  TimeTrialController controllerOf(TrialRun run) => TimeTrialController(
    run: run,
    onChanged: (_) => changes++,
    sounds: sounds,
  );

  List<List<int>> boats(TrialRun run) => [
    for (final entry in run.entries) entry.athleteIds,
  ];

  group('offsets', () {
    test('are all zero in a mass start', () {
      expect(runOf(gaps: {2: 10.s}).offsets, List.filled(4, Duration.zero));
    });

    test('add up the default and the custom gaps in a handicap', () {
      final run = runOf(startMode: .handicap, gaps: {4: 2.m});
      expect(run.offsets, [0.s, 30.s, 60.s, 180.s]);
    });

    test('follow the entries with their gaps when they are moved', () {
      final run = runOf(startMode: .handicap, gaps: {4: 2.m});
      final c = controllerOf(run)..move(3, 1);
      expect(boats(run), [
        [1],
        [4],
        [2],
        [3],
      ]);
      expect(run.offsets, [0.s, 120.s, 150.s, 180.s]);
      // The gap of the first one does not count, but it is not lost either.
      c.move(1, 0);
      expect(run.offsets, [0.s, 30.s, 60.s, 90.s]);
      c
        ..move(0, 1)
        ..setGap(run.entries[1], null)
        ..setDefaultInterval(10.s);
      expect(run.offsets, [0.s, 10.s, 20.s, 30.s]);
      c.dispose();
    });
  });

  group('entries', () {
    test('are joined and split', () {
      final run = runOf();
      final c = controllerOf(run)..join(run.entries[1], [run.entries[3]]);
      expect(boats(run), [
        [1],
        [2, 4],
        [3],
      ]);
      c.split(run.entries[1]);
      expect(boats(run), [
        [1],
        [2],
        [4],
        [3],
      ]);
      c.dispose();
    });

    test('keep their places when others come and go', () {
      final run = runOf();
      final c = controllerOf(run)
        ..join(run.entries[1], [run.entries[3]])
        ..setAthletes([2, 3, 5]);
      expect(boats(run), [
        [2],
        [3],
        [5],
      ]);
      c.dispose();
    });

    test('stay as they are once started', () {
      fakeAsync((async) {
        final run = runOf();
        final c = controllerOf(run)
          ..start()
          ..setAthletes([1]);
        expect(run.entries, hasLength(4));
        c.dispose();
      });
    });
  });

  group('measuring', () {
    test('a mass start counts down, then times everyone', () {
      fakeAsync((async) {
        final run = runOf();
        final c = controllerOf(run)..start();
        expect(c.elapsed, -5.s);
        async.elapse(3500.ms);
        expect(sounds.played, ['beep', 'beep']);
        // Too early.
        c.stop(run.entries[0]);
        expect(run.entries[0].finish, isNull);
        async.elapse(1500.ms);
        expect(sounds.played, ['beep', 'beep', 'beep', 'go']);

        async.elapse(61.s + 230.ms);
        c.stop(run.entries[2]);
        async.elapse(1.s);
        c
          ..stop(run.entries[0])
          // The second touch does not change the time.
          ..stop(run.entries[2]);
        expect(run.timeOf(run.entries[2]), 61.s + 230.ms);
        expect(run.timeOf(run.entries[0]), 62.s + 230.ms);
        expect(run.ranking.take(2), [run.entries[2], run.entries[0]]);
        expect(c.isMeasuring, isTrue);
        c.dispose();
      });
    });

    test('a handicap signals each start and times from it', () {
      fakeAsync((async) {
        final run = runOf(startMode: .handicap, gaps: {3: 45.s});
        final c = controllerOf(run)..start();
        async.elapse(5.s + 29.s);
        expect(c.isRunning(run.entries[0]), isTrue);
        expect(c.isRunning(run.entries[1]), isFalse);
        c.stop(run.entries[1]);
        expect(run.entries[1].isDone, isFalse);
        async.elapse(1.s);
        expect(c.isRunning(run.entries[1]), isTrue);
        final start = ['beep', 'beep', 'beep', 'go'];
        expect(sounds.played, [...start, ...start]);

        // The one who does not start needs no signal, the rest do not move.
        c.mark(run.entries[2], .didNotStart);
        async.elapse(75.s);
        expect(sounds.played, [...start, ...start, ...start]);
        expect(c.isRunning(run.entries[3]), isTrue);
        async.elapse(10.s);
        c
          ..stop(run.entries[3])
          ..stop(run.entries[1])
          ..stop(run.entries[0]);
        expect(run.timeOf(run.entries[3]), 10.s);
        expect(run.timeOf(run.entries[1]), 85.s);
        expect(run.timeOf(run.entries[0]), 115.s);
        expect(c.isMeasuring, isFalse);
        c.dispose();
      });
    });

    test('undo lets the time go on as if it had not stopped', () {
      fakeAsync((async) {
        final run = runOf();
        final [a, b, ...] = run.entries;
        final c = controllerOf(run)..start();
        async.elapse(15.s);
        c.stop(a);
        async.elapse(5.s);
        c
          ..stop(b)
          ..mark(b, .didNotFinish);
        expect(run.timeOf(b), isNull);
        // The mark goes first, and does not cost the time measured.
        c.undoLast();
        expect(run.timeOf(b), 15.s);
        c.undo(a);
        expect(c.isRunning(a), isTrue);
        async.elapse(5.s);
        c.stop(a);
        expect(run.timeOf(a), 20.s);
        c
          ..undoLast()
          ..undoLast();
        expect(c.canUndo, isFalse);
        c.dispose();
      });
    });

    test('goes on after all are done, if one is taken back', () {
      fakeAsync((async) {
        final run = runOf();
        final c = controllerOf(run)..start();
        async.elapse(15.s);
        run.entries.forEach(c.stop);
        expect(c.isMeasuring, isFalse);
        async.elapse(5.s);
        c.undoLast();
        async.elapse(5.s);
        c.stop(run.entries.last);
        expect(run.timeOf(run.entries.last), 20.s);
        c.dispose();
      });
    });

    test('goes on after the app was closed', () {
      fakeAsync((async) {
        final run = runOf(startMode: .handicap);
        final first = controllerOf(run)..start();
        async.elapse(5.s + 20.s);
        first
          ..stop(run.entries[0])
          ..dispose();
        async.elapse(60.s);
        sounds.played.clear();

        final c = controllerOf(run);
        expect(c.elapsed, 80.s);
        expect(c.isRunning(run.entries[2]), isTrue);
        expect(c.isRunning(run.entries[3]), isFalse);
        async.elapse(10.s);
        // Only the start still to come is signalled.
        expect(sounds.played, ['beep', 'beep', 'beep', 'go']);
        c.undoLast();
        expect(c.isRunning(run.entries[0]), isTrue);
        c.dispose();
      });
    });

    test('goes on after the app was closed with a time marked', () {
      fakeAsync((async) {
        final run = runOf();
        final entry = run.entries[0];
        final first = controllerOf(run)..start();
        async.elapse(15.s);
        first
          ..stop(entry)
          ..mark(entry, .didNotFinish)
          ..dispose();

        final c = controllerOf(run)..undo(entry);
        expect(run.timeOf(entry), 10.s);
        c.undo(entry);
        expect(c.isRunning(entry), isTrue);
        expect(c.canUndo, isFalse);
        c.dispose();
      });
    });

    test('does not follow the clock of the device, except after a sleep', () {
      fakeAsync((async) {
        // The stopwatch of the zone stays with the fake time.
        final run = runOf();
        final c = controllerOf(run)..start();
        async.elapse(15.s);
        final late = clock.now().add(20.s);
        final early = clock.now().subtract(20.s);
        withClock(Clock.fixed(early), c.resync);
        expect(c.elapsed, 10.s);
        withClock(Clock.fixed(late), c.resync);
        expect(c.elapsed, 30.s);
        c.dispose();
      });
    });

    test('starts over from the start list', () {
      fakeAsync((async) {
        final run = runOf();
        final c = controllerOf(run)..start();
        async.elapse(15.s);
        c
          ..stop(run.entries[0])
          ..mark(run.entries[1], .didNotStart)
          ..reset();
        expect(run.startedAt, isNull);
        expect(run.entries.any((entry) => entry.isDone), isFalse);
        expect(c.canUndo, isFalse);
        c.start();
        async.elapse(8.s);
        c.stop(run.entries[0]);
        expect(run.timeOf(run.entries[0]), 3.s);
        // Every change was there to be saved.
        expect(changes, 6);
        c.dispose();
      });
    });
  });

  test('those without a time are last, in the order of their start', () {
    final run = runOf();
    run.entries[0].status = .didNotStart;
    run.entries[1].finish = 70.s;
    run.entries[2]
      ..finish = 50.s
      ..status = .didNotFinish;
    run.entries[3].finish = 60.s;
    expect([for (final e in run.ranking) e.athleteIds.single], [4, 2, 1, 3]);
  });

  group('the block in a workout', () {
    const workout = Workout(
      name: 'Trials',
      parts: [
        WorkoutPartGroup(
          id: 1,
          repeat: 2,
          children: [
            TimeTrialBlock(
              id: 2,
              distanceId: 7,
              startMode: .handicap,
              defaultInterval: Duration(seconds: 45),
            ),
            Work(Duration(seconds: 10), id: 3),
          ],
        ),
      ],
    );

    test('makes a JSON round trip', () {
      final json = jsonDecode(jsonEncode(workout)) as Map<String, dynamic>;
      expect(jsonEncode(Workout.fromJson(json)), jsonEncode(workout));
    });

    test('waits, and knows which run it is', () {
      fakeAsync((async) {
        final c = WorkoutController(workout: workout, sounds: sounds)..play();
        async.elapse(10.m);
        expect(c.current, isA<TimeTrialBlock>());
        expect(c.occurrence, 0);
        c
          ..next()
          ..next();
        expect(c.current, isA<TimeTrialBlock>());
        expect(c.occurrence, 1);
        c.dispose();
      });
    });
  });

  test('times are shown as on a stopwatch, never rounded up', () {
    expect(245.s.toStopwatchString(), '4:05.00');
    expect((59.s + 999.ms).toStopwatchString(), '0:59.99');
    expect((59.s + 999.ms).toStopwatchString(decimals: 1), '0:59.9');
    expect((1.h + 2.m + 3.s + 45.ms).toStopwatchString(), '1:02:03.04');
    expect(90.s.toStopwatchString(decimals: 0), '1:30');
  });
}
