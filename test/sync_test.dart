import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/data_host.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sync/merge.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/data/sync/sync_service.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_server.dart';

/// Runs the tests of the sync with a real server, just installed, whose coach
/// is "edzo" with the password "titkos-jelszo".
final realServer = Platform.environment['EVOSTREAM_SERVER'];

final serverAddress = Uri.parse(realServer ?? 'https://team.example/evo/');

/// A phone with the app.
class Device {
  Device(this._client) {
    host = _open();
  }

  final http.Client _client;
  final local = AppDatabase(NativeDatabase.memory());
  final team = AppDatabase(NativeDatabase.memory());
  final online = ValueNotifier(true);
  late Future<DataHost> host;

  /// Called with each request, to fail it before or after it is served.
  FutureOr<void> Function(String route)? before;
  FutureOr<void> Function(String route)? after;

  Future<DataHost> _open() => DataHost.open(
    local: local,
    team: team,
    online: online,
    httpClient: MockClient((request) async {
      final route = request.url.queryParameters['r']!;
      await before?.call(route);
      final copy = http.Request(request.method, request.url)
        ..headers.addAll(request.headers)
        ..bodyBytes = request.bodyBytes;
      final response = await http.Response.fromStream(
        await _client.send(copy),
      );
      await after?.call(route);
      return response;
    }),
  );

  /// Opens the app again.
  Future<void> restart() async {
    await (await host).data.sync?.stop();
    await (host = _open());
  }

  Future<AppData> get data async => (await host).data;

  Future<SyncService> get sync async => (await data).sync!;

  Future<void> join({bool keepApart = false}) async {
    final signIn = await (await host).signIn(
      server: serverAddress,
      username: 'edzo',
      password: 'titkos-jelszo',
    );
    await (await host).connect(signIn, keepApart: keepApart);
    await syncNow();
  }

  /// Fails the test if the sync does.
  Future<void> syncNow() async {
    // The one that may be running could have missed the last changes.
    await (await sync).sync();
    await (await sync).sync();
    expect((await sync).error, isNull);
    expect((await sync).pending, 0);
  }

  Future<List<String>> get athletes async => [
    for (final athlete in await (await data).athletes.getAll()) athlete.name,
  ];

  Future<void> close() async {
    await (await host).data.sync?.stop();
    await local.close();
    await team.close();
  }
}

void main() {
  late FakeServer server;
  late Device a;
  late Device b;
  final client = http.Client();

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeServer();
    a = Device(realServer == null ? server.client : client);
    b = Device(realServer == null ? server.client : client);
  });

  tearDown(() async {
    await a.close();
    await b.close();
  });

  Future<int> athleteNamed(Device device, String name) async =>
      (await (await device.data).athletes.getAll())
          .singleWhere((athlete) => athlete.name == name)
          .id;

  /// Unlike the ones of the tests before, if the server is a real one.
  final run = DateTime.now().millisecondsSinceEpoch % 1000000;
  var count = 0;
  String unique(String name) => '$name-$run-${count++}';

  group('sync', () {
    test('everything gets to the other device, with other ids', () async {
      final data = await a.data;
      // So that the ids are not the same on the two.
      for (final name in ['X', 'Y']) {
        await (await b.data).athletes.add(unique(name));
        await (await b.data).distances.save(TrialDistance(name: unique(name)));
      }
      await b.join();

      final anna = unique('Anna');
      final athletes = [
        await data.athletes.add(anna),
        await data.athletes.add(unique('Bence')),
      ];
      final coach = await data.coaches.add(unique('Edit'));
      final distance = await data.distances.save(
        TrialDistance(name: unique('Bay loop'), meters: 1850),
      );
      final name = unique('Trials');
      final workout = Workout(
        name: name,
        parts: [
          Prepare(5.s, id: 1),
          WorkoutPartGroup(
            id: 2,
            repeat: 2,
            rest: Rest(10.s, id: -2),
            children: [TimeTrialBlock(id: 3, distanceId: distance)],
          ),
        ],
      );
      await data.workouts.save(workout);
      final id = await data.sessions.save(
        WorkoutSession(
          workout: workout,
          plannedAt: DateTime(2027, 1, 2, 16),
          athleteIds: athletes,
          coachIds: [coach],
          note: 'Szél és "idézet" 🚣',
          weather: const Weather(condition: .snow, tempC: -2, windMs: 3),
        ),
      );
      await data.trials.save(
        id,
        TrialRun(
          partId: 3,
          round: 1,
          distance: TrialDistance(id: distance, name: 'Bay loop'),
          startMode: .handicap,
          defaultInterval: 30.s,
          startedAt: DateTime(2027, 1, 2, 16, 5),
          entries: [
            TrialEntry(athleteIds: [athletes[1]], finish: 90.s),
            TrialEntry(athleteIds: [athletes[0]], gap: 45.s),
          ],
        ),
      );
      await a.join();
      await b.syncNow();

      final other = await b.data;
      final plan = (await other.workouts.getAll()).singleWhere(
        (plan) => plan.name == name,
      );
      final group = plan.parts[1] as WorkoutPartGroup;
      final block = group.children.single as TimeTrialBlock;
      expect(block.distanceId, isNot(distance));
      expect(
        (await other.distances.find(block.distanceId!)).meters,
        1850,
      );

      final session = (await other.sessions.watchAll().first).singleWhere(
        (session) => session.workout.name == name,
      );
      expect(session.plannedAt, DateTime(2027, 1, 2, 16));
      expect(session.note, 'Szél és "idézet" 🚣');
      expect(session.weather!.windMs, 3);
      expect(session.coachIds, hasLength(1));
      final annaThere = await athleteNamed(b, anna);
      expect(annaThere, isNot(athletes[0]));
      expect(session.athleteIds, contains(annaThere));
      final trial = (await other.trials.ofSession(session.id!)).single;
      expect(trial.distance!.id, block.distanceId);
      expect(trial.startedAt, DateTime(2027, 1, 2, 16, 5));
      expect(trial.entries[0].finish, 90.s);
      expect(trial.entries[1].athleteIds, [annaThere]);
      expect(trial.entries[1].gap, 45.s);
    });

    test('a changed and a deleted row get over too', () async {
      await a.join();
      await b.join();
      final name = unique('Plan');
      await (await a.data).workouts.save(Workout(name: name, parts: const []));
      await a.syncNow();
      await b.syncNow();
      Future<List<Workout>> plans(Device device) async => [
        for (final plan in await (await device.data).workouts.getAll())
          if (plan.name.startsWith(name)) plan,
      ];
      final plan = (await plans(b)).single;
      await (await b.data).workouts.save(
        Workout(id: plan.id, name: '$name 2', parts: const [Work(null, id: 1)]),
      );
      await b.syncNow();
      await a.syncNow();
      expect((await plans(a)).single.name, '$name 2');
      expect((await plans(a)).single.parts, hasLength(1));

      await (await a.data).workouts.delete((await plans(a)).single.id!);
      await a.syncNow();
      await b.syncNow();
      expect(await plans(b), isEmpty);
    });

    test('changes of both to one session are merged', () async {
      await a.join();
      final names = [for (var i = 0; i < 4; i++) unique('Athlete $i')];
      final data = await a.data;
      final ids = [for (final name in names) await data.athletes.add(name)];
      final plan = Workout(name: unique('Merged'), parts: const []);
      final id = await data.sessions.save(
        WorkoutSession(workout: plan, athleteIds: ids.take(2).toList()),
      );
      TrialRun runOf(List<int> athletes) => TrialRun(
        partId: 3,
        round: 0,
        startMode: .mass,
        defaultInterval: 30.s,
        startedAt: DateTime(2027),
        entries: [
          for (final athlete in athletes) TrialEntry(athleteIds: [athlete]),
        ],
      );
      await data.trials.save(id, runOf(ids.take(2).toList()));
      await a.syncNow();
      await b.join();

      Future<WorkoutSession> sessionOf(Device device) async =>
          (await (await device.data).sessions.watchAll().first).singleWhere(
            (session) => session.workout.name == plan.name,
          );
      Future<void> edit(
        Device device, {
        required String add,
        required int entry,
        String? note,
        Weather? weather,
      }) async {
        final data = await device.data;
        final session = await sessionOf(device);
        await data.sessions.save(
          WorkoutSession(
            id: session.id,
            workout: plan,
            athleteIds: [
              ...session.athleteIds,
              await athleteNamed(device, add),
            ],
            note: note ?? session.note,
            weather: weather ?? session.weather,
          ),
        );
        final run = (await data.trials.ofSession(session.id!)).single;
        run.entries[entry].finish = Duration(minutes: 1 + entry);
        await data.trials.save(session.id!, run);
      }

      // Both without a connection.
      await edit(a, add: names[2], entry: 0, note: 'From A');
      await edit(
        b,
        add: names[3],
        entry: 1,
        weather: const Weather(tempC: 5),
      );
      await b.syncNow();
      await a.syncNow();
      await b.syncNow();

      for (final device in [a, b]) {
        final session = await sessionOf(device);
        expect(session.note, 'From A');
        expect(session.weather!.tempC, 5);
        expect(session.athleteIds, hasLength(4));
        final run = (await (await device.data).trials.ofSession(
          session.id!,
        )).single;
        expect(
          [for (final entry in run.entries) entry.finish],
          [1.m, 2.m],
        );
      }
    });

    test('the later one wins, and a change wins over a deletion', () async {
      await a.join();
      final data = await a.data;
      final name = unique('Anna');
      final anna = await data.athletes.add(name);
      final plan = Workout(name: unique('Plan'), parts: const []);
      final session = await data.sessions.save(WorkoutSession(workout: plan));
      await a.syncNow();
      await b.join();

      final other = await b.data;
      await other.athletes.rename(await athleteNamed(b, name), '$name B');
      final there = (await other.sessions.watchAll().first).singleWhere(
        (session) => session.workout.name == plan.name,
      );
      await other.sessions.delete(there.id!);
      await b.syncNow();
      await data.athletes.rename(anna, '$name A');
      await data.sessions.start(session);
      await a.syncNow();
      await b.syncNow();

      for (final device in [a, b]) {
        expect(await device.athletes, contains('$name A'));
        expect(await device.athletes, isNot(contains('$name B')));
        final sessions = await (await device.data).sessions.watchAll().first;
        expect(
          sessions
              .singleWhere((session) => session.workout.name == plan.name)
              .status,
          SessionStatus.running,
        );
      }
    });

    test('a session deleted while it runs elsewhere comes back', () async {
      await a.join();
      final data = await a.data;
      final plan = Workout(name: unique('Plan'), parts: const []);
      final id = await data.sessions.save(WorkoutSession(workout: plan));
      await data.sessions.start(id);
      await a.syncNow();
      await b.join();
      final other = await b.data;
      final there = (await other.sessions.watchAll().first).singleWhere(
        (session) => session.workout.name == plan.name,
      );
      await other.sessions.delete(there.id!);
      await b.syncNow();
      await a.syncNow();

      await data.sessions.finish(id);
      await a.syncNow();
      await b.syncNow();
      expect(
        (await other.sessions.find(there.id!)).status,
        SessionStatus.finished,
      );
      expect(
        (await other.sessions.watchAll().first).map((s) => s.id),
        contains(there.id),
      );
    });

    test('a lost answer makes no duplicates', () async {
      await a.join();
      var lost = false;
      a.after = (route) {
        if (route == 'sync/push' && !lost) {
          lost = true;
          throw http.ClientException('lost');
        }
      };
      final name = unique('Anna');
      final id = await (await a.data).athletes.add(name);
      await (await a.sync).sync();
      await (await a.sync).sync();
      expect(lost, isTrue);
      await (await a.data).athletes.rename(id, '$name 2');
      await a.syncNow();
      await b.join();
      expect(
        (await b.athletes).where((athlete) => athlete.startsWith(name)),
        ['$name 2'],
      );
    });

    test('what is changed during the upload is uploaded after', () async {
      await a.join();
      final data = await a.data;
      final name = unique('Anna');
      final id = await data.athletes.add(name);
      a.after = (route) async {
        if (route != 'sync/push') return;
        a.after = null;
        await data.athletes.rename(id, '$name 2');
      };
      await (await a.sync).sync();
      await a.syncNow();
      await b.join();
      expect(await b.athletes, contains('$name 2'));
      expect(await b.athletes, isNot(contains(name)));
    });

    test(
      'an athlete gets their own sessions and times, and no more',
      () async {
        await a.join();
        final data = await a.data;
        final anna = await data.athletes.add(unique('Anna'));
        final bence = await data.athletes.add(unique('Bence'));
        final name = unique('Trials');
        final workout = Workout(
          name: name,
          parts: const [TimeTrialBlock(id: 1)],
        );
        await data.workouts.save(workout);
        final id = await data.sessions.save(
          WorkoutSession(
            workout: workout,
            plannedAt: DateTime(2027),
            athleteIds: [anna, bence],
          ),
        );
        await data.sessions.save(
          WorkoutSession(
            workout: workout,
            plannedAt: DateTime(2027),
            athleteIds: [bence],
          ),
        );
        await data.trials.save(
          id,
          TrialRun(
            partId: 1,
            round: 0,
            startMode: .handicap,
            defaultInterval: 30.s,
            startedAt: DateTime(2027),
            entries: [
              TrialEntry(athleteIds: [bence], finish: 100.s),
              TrialEntry(athleteIds: [anna], finish: 120.s),
            ],
          ),
        );
        await a.syncNow();
        final uuid = await data.store.uuidOfPerson(anna, isCoach: false);
        final invite = await (await a.sync).client.post('invites', {
          'role': 'athlete',
          'profileId': uuid,
        });

        final signIn = await (await b.host).signIn(
          server: serverAddress,
          username: unique('anna'),
          password: 'titkos-jelszo',
          code: invite['code'] as String,
        );
        expect(signIn.user.isCoach, isFalse);
        await (await b.host).connect(signIn, keepApart: false);
        await b.syncNow();

        final other = await b.data;
        expect(await other.workouts.getAll(), isEmpty);
        final session = (await other.sessions.watchAll().first).single;
        expect(session.workout.name, name);
        expect(session.athleteIds, hasLength(2));
        final results = await other.trials.resultsIn(session.id!, uuid);
        expect(results.single.time, 90.s);
        final run = (await other.trials.ofSession(session.id!)).single;
        expect(run.entries, hasLength(1));

        // Taken out of the session, so that is gone from the device as well.
        await data.sessions.save(
          WorkoutSession(
            id: id,
            workout: workout,
            plannedAt: DateTime(2027),
            athleteIds: [bence],
          ),
        );
        await a.syncNow();
        await b.syncNow();
        expect(await other.sessions.watchAll().first, isEmpty);
        expect(await other.trials.watchResultsOf(uuid).first, isEmpty);
      },
      skip: realServer == null
          ? 'The fake server gives everyone the same'
          : null,
    );

    test('a long time offline, in many pages', () async {
      await a.join();
      final prefix = unique('Many');
      for (var i = 0; i < 230; i++) {
        await (await a.data).athletes.add('$prefix $i');
      }
      await a.syncNow();
      await b.join();
      expect(
        (await b.athletes).where((name) => name.startsWith(prefix)),
        hasLength(230),
      );
    });
  });

  // The rest is about what the app does on its own, with a server that fails
  // when it has to.
  if (realServer != null) return;

  test('a record the server does not take holds up nothing else', () async {
    await a.join();
    await b.join();
    await (await b.data).athletes.add('Bence');
    await b.syncNow();
    final refusing = Device(
      MockClient(
        (request) async => request.url.queryParameters['r'] == 'sync/push'
            ? http.Response('{"results": [{"error": "invalid"}]}', 200)
            : server.handle(request),
      ),
    );
    await (await refusing.data).athletes.add('Anna');
    final signIn = await (await refusing.host).signIn(
      server: serverAddress,
      username: 'edzo',
      password: 'titkos-jelszo',
    );
    await (await refusing.host).connect(signIn, keepApart: false);
    await (await refusing.sync).sync();
    expect((await refusing.sync).error, SyncService.rejected);
    expect((await refusing.sync).pending, 1);
    expect(await refusing.athletes, ['Anna', 'Bence']);
    await refusing.close();
  });

  group('the host', () {
    test('takes the data on the device into the team', () async {
      await (await a.data).athletes.add('Anna');
      await a.join();
      expect(server.records, hasLength(1));
      expect(await a.athletes, ['Anna']);

      await a.restart();
      expect(await a.athletes, ['Anna']);
      expect((await a.sync).user.name, 'Edit');

      await (await a.host).disconnect();
      expect((await a.data).sync, isNull);
      expect(await a.athletes, isEmpty);
      expect(server.tokens, isEmpty);
      await a.restart();
      expect((await a.data).sync, isNull);
    });

    test('or keeps it apart until the app leaves the team', () async {
      await (await a.data).athletes.add('Anna');
      await a.join(keepApart: true);
      expect(server.records, isEmpty);
      expect(await a.athletes, isEmpty);
      await (await a.data).athletes.add('Bence');
      await a.restart();
      expect(await a.athletes, ['Bence']);

      await (await a.host).disconnect();
      expect(await a.athletes, ['Anna']);
      // The next one finds nothing of the one before.
      server.records.clear();
      await a.join(keepApart: true);
      expect(await a.athletes, isEmpty);
    });

    test('goes on with what is waiting after a new login', () async {
      await a.join();
      server.tokens.clear();
      await (await a.data).athletes.add('Anna');
      await (await a.sync).sync();
      expect((await a.sync).error, ServerException.unauthorized);
      await a.restart();
      expect(await a.athletes, ['Anna']);

      final host = await a.host;
      await host.reconnect(
        await host.signIn(
          server: serverAddress,
          username: 'edzo',
          password: 'titkos-jelszo',
        ),
      );
      await a.syncNow();
      expect(server.records, hasLength(1));
    });

    test('tells what is wrong with a server', () async {
      Future<void> fails(http.Response? response, String code) async {
        final device = Device(
          MockClient(
            (_) async => response ?? (throw http.ClientException('no')),
          ),
        );
        await expectLater(
          (await device.host).signIn(
            server: serverAddress,
            username: 'edzo',
            password: 'x',
          ),
          throwsA(
            isA<ServerException>().having((e) => e.code, 'code', code),
          ),
        );
        await device.close();
      }

      await fails(null, ServerException.unreachable);
      await fails(http.Response('<html>', 200), ServerException.notAServer);
      await fails(http.Response('', 301), ServerException.notAServer);
      await fails(
        http.Response(
          '{"app":"evostream","installed":true,"api":2,"authorization":true}',
          200,
        ),
        ServerException.appTooOld,
      );
      await fails(
        http.Response(
          '{"app":"evostream","installed":true,"api":1,"authorization":false}',
          200,
        ),
        ServerException.noAuthorization,
      );
    });
  });

  test('a database of the version before gets the new table', () async {
    final file = File(
      '${Directory.systemTemp.createTempSync('evostream').path}/old.sqlite',
    );
    addTearDown(() => file.parent.deleteSync(recursive: true));
    var db = AppDatabase(NativeDatabase(file));
    await AppData(db).athletes.add('Anna');
    await db.customStatement('DROP TABLE connections');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    expect(await db.select(db.connections).get(), isEmpty);
    expect((await AppData(db).athletes.getAll()).single.name, 'Anna');
    await db.close();
  });

  test('addresses are read as they are typed', () {
    String? read(String text) => parseServerLink(text)?.server.toString();
    expect(read(' csapat.hu '), 'https://csapat.hu/');
    expect(read('http://csapat.hu/evostream'), 'https://csapat.hu/evostream/');
    expect(read('csapat.hu/evo/install.php'), 'https://csapat.hu/evo/');
    expect(read('192.168.1.5:8080/evo'), 'http://192.168.1.5:8080/evo/');
    expect(read('10.example.com'), 'https://10.example.com/');
    expect(read(''), isNull);
    expect(read('nem egy cím'), isNull);

    final link = inviteLink(Uri.parse('https://csapat.hu/evo/'), 'ABC-12');
    expect(parseServerLink('$link'), (
      server: Uri.parse('https://csapat.hu/evo/'),
      code: 'ABC-12',
    ));
  });

  test('merging', () {
    Map<String, dynamic>? merge(
      Map<String, dynamic>? base,
      Map<String, dynamic>? mine,
      Map<String, dynamic>? theirs,
    ) => mergeRecords(base: base, mine: mine, theirs: theirs);
    Map<String, dynamic> entry(String uuid, int position, {int? finish}) => {
      'uuid': uuid,
      'position': position,
      'finishMs': finish,
    };

    expect(merge({'a': 1, 'b': 1}, {'a': 2, 'b': 1}, {'a': 1, 'b': 3}), {
      'a': 2,
      'b': 3,
    });
    expect(merge({'a': 1}, {'a': 2}, {'a': 3}), {'a': 2});
    expect(merge(null, {'a': 2}, {'a': 3}), {'a': 2});
    expect(merge({'a': 1}, null, {'a': 3}), {'a': 3});
    expect(merge({'a': 1}, null, {'a': 1}), isNull);
    expect(merge({'a': 1}, {'a': 2}, null), {'a': 2});
    // Added by one, removed by the other.
    expect(
      merge(
        {
          'athleteIds': ['a', 'b'],
        },
        {
          'athleteIds': ['b', 'c'],
        },
        {
          'athleteIds': ['a', 'b', 'd'],
        },
      ),
      {
        'athleteIds': ['b', 'c', 'd'],
      },
    );
    // One removes an entry that the other measured, and one that it did not.
    expect(
      merge(
        {
          'entries': [entry('a', 0), entry('b', 1), entry('c', 2)],
        },
        {
          'entries': [entry('c', 0, finish: 5)],
        },
        {
          'entries': [entry('a', 0, finish: 9), entry('b', 1), entry('c', 2)],
        },
      ),
      {
        'entries': [entry('a', 0, finish: 9), entry('c', 0, finish: 5)],
      },
    );
  });

  group('on its own', () {
    /// Runs [body] in fake time, on a device that has joined.
    void withTime(
      void Function(FakeAsync time, AppData data, SyncService sync) body,
    ) {
      fakeAsync((time) {
        final device = Device(server.client);
        late AppData data;
        unawaited(device.join().then((_) async => data = await device.data));
        time.elapse(1.s);
        server.requests.clear();
        body(time, data, data.sync!);
        unawaited(device.close());
        time.elapse(1.s);
      });
    }

    test('a change is uploaded soon, together with the next', () {
      withTime((time, data, sync) {
        unawaited(data.athletes.add('Anna'));
        time.elapse(2.s);
        expect(sync.pending, 1);
        unawaited(data.athletes.add('Bence'));
        time.elapse(2.s);
        expect(server.requests, isEmpty);
        time.elapse(2.s);
        expect(server.requests, ['sync/push', 'sync/pull']);
        expect(sync.pending, 0);
        // And then it is quiet.
        time.elapse(10.m);
        expect(server.requests, hasLength(2));
      });
    });

    test('a failed one is tried again, less and less often', () {
      withTime((time, data, sync) {
        server.error = 'server_error';
        unawaited(data.athletes.add('Anna'));
        time.elapse(4.s);
        expect(sync.error, 'server_error');
        expect(server.requests, hasLength(1));
        time.elapse(10.s);
        expect(server.requests, hasLength(2));
        time.elapse(10.s);
        expect(server.requests, hasLength(2));
        time.elapse(10.s);
        expect(server.requests, hasLength(3));
        time.elapse(60.m);
        expect(server.requests.length, inInclusiveRange(12, 18));

        server.error = null;
        time.elapse(5.m);
        expect(sync.error, isNull);
        expect(server.records, hasLength(1));
      });
    });

    test('nothing is tried without a connection, until it is back', () {
      fakeAsync((time) {
        final device = Device(server.client);
        late AppData data;
        unawaited(device.join().then((_) async => data = await device.data));
        time.elapse(1.s);
        server.requests.clear();
        device.online.value = false;
        unawaited(data.athletes.add('Anna'));
        time.elapse(10.m);
        expect(server.requests, isEmpty);
        expect(data.sync!.pending, 1);
        device.online.value = true;
        time.elapse(1.s);
        expect(server.records, hasLength(1));
        unawaited(device.close());
        time.elapse(1.s);
      });
    });
  });
}
