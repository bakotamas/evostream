import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:drift/native.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/models/session/session_recorder.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/trial/trial_setup.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_controller.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter_test/flutter_test.dart';

import 'silent_sounds.dart';

final workout = Workout(
  name: 'Intervals',
  parts: [
    Prepare(5.s, id: 1),
    WorkoutPartGroup(
      id: 3,
      repeat: 2,
      rest: Rest(10.s, id: -3),
      children: [Work(20.s, id: 4)],
    ),
    const Finish(null, id: 2),
  ],
);

void main() {
  late AppDatabase db;
  late AppData data;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    data = AppData(db);
  });

  tearDown(() => db.close());

  Future<QueryRow> rowOf(String table, int id) => db
      .customSelect(
        'SELECT * FROM $table WHERE id = ?',
        variables: [Variable(id)],
      )
      .getSingle();

  test('people are listed by name, whatever the accents', () async {
    for (final name in ['Zoé', 'Ádám', 'bence', 'Anna']) {
      await data.athletes.add(name);
    }
    await data.coaches.add('Edit');

    final athletes = await data.athletes.watchAll().first;
    expect(
      [for (final a in athletes) a.name],
      ['Ádám', 'Anna', 'bence', 'Zoé'],
    );
    final coaches = await data.coaches.watchAll().first;
    expect(coaches.single.name, 'Edit');
  });

  test('a changed row waits for upload in a new version', () async {
    final id = await data.athletes.add('Anna');
    final added = await rowOf('athletes', id);
    expect(added.read<bool>('dirty'), isTrue);
    expect(added.read<int>('version'), 1);
    expect(added.readNullable<int>('rev'), isNull);
    expect(added.read<String>('uuid'), hasLength(36));

    // As if it was uploaded.
    await db.customStatement('UPDATE athletes SET dirty = 0, rev = 7');
    await data.athletes.rename(id, 'Panna');
    await data.athletes.setArchived(id, true);

    final changed = await rowOf('athletes', id);
    expect(changed.read<String>('name'), 'Panna');
    expect(changed.read<bool>('archived'), isTrue);
    expect(changed.read<bool>('dirty'), isTrue);
    expect(changed.read<int>('version'), 3);
    expect(changed.read<int>('rev'), 7);
    expect(changed.read<String>('uuid'), added.read<String>('uuid'));
  });

  test('distances are saved and changed', () async {
    await data.distances.save(
      const TrialDistance(name: 'Öbölkör', description: 'Balra', meters: 1850),
    );
    final saved = (await data.distances.watchAll().first).single;
    expect(saved.meters, 1850);
    await data.distances.save(TrialDistance(id: saved.id, name: 'Kör'));
    final changed = (await data.distances.watchAll().first).single;
    expect(changed.id, saved.id);
    expect(changed.name, 'Kör');
    expect(changed.description, '');
    expect(changed.meters, isNull);
  });

  test('a deleted plan is gone from the list, not from the database', () async {
    await data.workouts.save(workout);
    final saved = (await data.workouts.watchAll().first).single;
    expect(saved.toJson(), workout.toJson());

    await data.workouts.delete(saved.id!);
    expect(await data.workouts.watchAll().first, isEmpty);
    final row = await rowOf('workouts', saved.id!);
    expect(row.read<bool>('deleted'), isTrue);
  });

  test('a session keeps its own copy of the plan', () async {
    await data.workouts.save(workout);
    final plan = (await data.workouts.watchAll().first).single;
    final id = await data.sessions.save(WorkoutSession(workout: plan));
    await data.workouts.save(
      Workout(id: plan.id, name: 'Changed', parts: const []),
    );
    final session = await data.sessions.find(id);
    expect(session.workout.toJson(), workout.toJson());
  });

  test('the details of a session are saved and changed', () async {
    final anna = await data.athletes.add('Anna');
    final bence = await data.athletes.add('Bence');
    final coach = await data.coaches.add('Edit');
    final plannedAt = DateTime(2027, 1, 2, 16, 30);
    final id = await data.sessions.save(
      WorkoutSession(
        workout: workout,
        plannedAt: plannedAt,
        athleteIds: [anna, bence],
        coachIds: [coach],
        note: 'Warm clothes',
        weather: const Weather(
          condition: WeatherCondition.snow,
          tempC: -2,
          windMs: 3.5,
          windDir: WindDirection.nw,
        ),
      ),
    );

    // A list that is on the screen notices the change of the people too.
    final counts = data.sessions.watchAll().map(
      (sessions) => sessions.single.athleteIds.length,
    );
    final expectation = expectLater(counts, emitsInOrder([2, 1]));
    await pumpEventQueue();

    var session = await data.sessions.find(id);
    expect(session.plannedAt, plannedAt);
    expect(session.athleteIds, [anna, bence]);
    expect(session.coachIds, [coach]);
    expect(session.note, 'Warm clothes');
    expect(session.weather!.condition, WeatherCondition.snow);
    expect(session.weather!.tempC, -2);
    expect(session.weather!.windMs, 3.5);
    expect(session.weather!.windDir, WindDirection.nw);

    await data.sessions.save(
      WorkoutSession(id: id, workout: workout, athleteIds: [bence]),
    );
    session = await data.sessions.find(id);
    expect(session.athleteIds, [bence]);
    expect(session.coachIds, isEmpty);
    expect(session.weather, isNull);
    await expectation;
  });

  test('saving the details does not touch how far the session got', () async {
    final id = await data.sessions.save(WorkoutSession(workout: workout));
    final stale = await data.sessions.find(id);
    final startedAt = DateTime(2027, 1, 2, 16);
    await withClock(Clock.fixed(startedAt), () => data.sessions.start(id));
    await data.sessions.save(stale);

    final session = await data.sessions.find(id);
    expect(session.status, SessionStatus.running);
    expect(session.startedAt, startedAt);
  });

  test('saving the progress is not a change to sync', () async {
    final id = await data.sessions.save(WorkoutSession(workout: workout));
    expect(await data.sessions.progressOf(id), isNull);
    for (final step in [1, 2]) {
      await data.sessions.saveProgress(
        id,
        WorkoutProgress(step: step, elapsed: 1500.ms),
      );
    }
    final progress = await data.sessions.progressOf(id);
    expect(progress!.step, 2);
    expect(progress.elapsed, 1500.ms);
    expect((await rowOf('sessions', id)).read<int>('version'), 1);
  });

  group('time trials', () {
    const block = TimeTrialBlock(id: 5, startMode: .handicap);
    const trials = Workout(name: 'Trials', parts: [block]);
    late int sessionId;
    late List<int> athletes;

    setUp(() async {
      athletes = [
        for (final name in ['Anna', 'Bence', 'Csaba'])
          await data.athletes.add(name),
      ];
      sessionId = await data.sessions.save(
        WorkoutSession(workout: trials, athleteIds: athletes),
      );
    });

    Future<TrialRun> open(int round, {TimeTrialBlock block = block}) =>
        trialRunOf(data, sessionId: sessionId, block: block, round: round);

    test('a run is saved and changed along with its session', () async {
      final distanceId = await data.distances.save(
        const TrialDistance(name: 'Bay loop', meters: 1850),
      );
      final run = await open(0, block: block.withDistance(distanceId));
      expect(run.distance!.name, 'Bay loop');
      run.entries[1].gap = 2.m;
      // Not awaited, as while measuring.
      final first = data.trials.save(sessionId, run);
      run.startedAt = DateTime(2027, 1, 2, 16);
      run.entries[0].finish = 61230.ms;
      run.entries[2].status = .didNotStart;
      await (first, data.trials.save(sessionId, run)).wait;
      await data.distances.save(
        TrialDistance(id: distanceId, name: 'Renamed'),
      );

      final saved = (await data.trials.ofSession(sessionId)).single;
      expect(saved.id, run.id);
      expect(saved.startedAt, run.startedAt);
      expect(saved.startMode, TrialStartMode.handicap);
      expect(saved.defaultInterval, 30.s);
      expect(saved.distance!.id, distanceId);
      expect(saved.distance!.name, 'Bay loop');
      expect(saved.distance!.meters, 1850);
      expect(
        [for (final entry in saved.entries) entry.athleteIds.single],
        athletes,
      );
      expect(saved.entries[0].finish, 61230.ms);
      expect(saved.entries[1].gap, 2.m);
      expect(saved.entries[2].status, TrialEntryStatus.didNotStart);
      expect(
        (await rowOf('trial_entries', saved.entries[2].id!)).read<int>(
          'offset_ms',
        ),
        150000,
      );
      expect((await rowOf('sessions', sessionId)).read<int>('version'), 3);
    });

    test('an entry keeps its row while others are joined', () async {
      final run = await open(0);
      await data.trials.save(sessionId, run);
      final ids = [for (final entry in run.entries) entry.id];
      final uuid = (await rowOf(
        'trial_entries',
        ids[0]!,
      )).read<String>('uuid');
      run.entries[0].athleteIds = [athletes[0], athletes[2]];
      run.entries.removeAt(2);
      await data.trials.save(sessionId, run);

      final saved = (await data.trials.ofSession(sessionId)).single;
      expect([for (final entry in saved.entries) entry.id], ids.take(2));
      expect(saved.entries[0].athleteIds, [athletes[0], athletes[2]]);
      expect(
        (await rowOf('trial_entries', ids[0]!)).read<String>('uuid'),
        uuid,
      );
    });

    test('the next run is offered the boats of the one before', () async {
      final first = await open(0);
      first
        ..startMode = .mass
        ..defaultInterval = 20.s
        ..distance = const TrialDistance(name: 'Lap')
        ..startedAt = DateTime(2027);
      first.entries
        ..insert(0, first.entries.removeAt(2))
        ..[1].gap = 45.s
        ..[1].finish = 90.s;
      await data.trials.save(sessionId, first);

      final next = await open(1);
      expect(next.id, isNull);
      expect(next.startedAt, isNull);
      expect(next.startMode, TrialStartMode.mass);
      expect(next.defaultInterval, 20.s);
      expect(next.distance!.name, 'Lap');
      expect(
        [for (final entry in next.entries) entry.athleteIds.single],
        [athletes[2], athletes[0], athletes[1]],
      );
      expect(next.entries[1].gap, 45.s);
      expect(next.entries[1].finish, isNull);

      // Another block brings its own settings.
      final other = await open(0, block: const TimeTrialBlock(id: 6));
      expect(other.defaultInterval, 30.s);
      expect(other.distance, isNull);
      expect(other.entries.first.athleteIds, [athletes[2]]);

      // The one started is opened as it is, whoever is there by now.
      await data.sessions.save(
        WorkoutSession(id: sessionId, workout: trials),
      );
      expect((await open(0)).entries, hasLength(3));
      expect((await open(1)).entries, isEmpty);
    });
  });

  group('SessionRecorder', () {
    late int id;
    late WorkoutController controller;
    late SessionRecorder recorder;

    setUp(() async {
      id = await data.sessions.save(WorkoutSession(workout: workout));
      await data.sessions.start(id);
      controller = WorkoutController(workout: workout, sounds: SilentSounds());
      recorder = SessionRecorder(
        sessionId: id,
        controller: controller,
        sessions: data.sessions,
      );
    });

    test('a workout goes on where it was left', () async {
      controller
        ..next()
        ..next()
        ..currentElapsed = 4.s;
      recorder.dispose();
      controller.dispose();

      final resumed = WorkoutController(
        workout: (await data.sessions.find(id)).workout,
        progress: await data.sessions.progressOf(id),
        sounds: SilentSounds(),
      );
      expect(resumed.current!.id, -3);
      expect(resumed.currentElapsed, 4.s);
      expect(resumed.path.single.index, 0);
      expect(resumed.running, isFalse);
      resumed.dispose();
    });

    test('reaching the finish ends the session, once', () async {
      for (var i = 0; i < 4; i++) {
        controller.next();
      }
      expect(controller.current, isA<Finish>());
      controller.previous();
      recorder.dispose();
      controller.dispose();

      final session = await data.sessions.find(id);
      expect(session.status, SessionStatus.finished);
      expect(session.finishedAt, isNotNull);
      expect(await data.sessions.progressOf(id), isNull);
    });
  });
}
