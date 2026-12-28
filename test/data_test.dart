import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:drift/native.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/models/session/session_recorder.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial_distance.dart';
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
