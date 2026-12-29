/// This file contains the tests that take screenshots of the app.
///
/// Run it with `flutter test --update-goldens` to generate the screenshots
/// or `flutter test` to compare the screenshots to the golden files.
library;

import 'package:clock/clock.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/data_host.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/main.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_editor_screen.dart';
import 'package:evostream/models/workout/workout_screen.dart';
import 'package:evostream/screens/home_screen.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';

import 'fake_server.dart';
import 'pump_app.dart';

void main() {
  group('Screenshot:', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    setUp(() {
      // There is no screen to keep awake.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler(
            'dev.flutter.pigeon.wakelock_plus_platform_interface'
            '.WakelockPlusApi.toggle',
            (_) async => const StandardMessageCodec().encodeMessage([null]),
          );
    });

    _screenshot('1_home', home: const HomeScreen(), seed: _seedTeam);

    Future<void> Function(WidgetTester tester) open(List<String> labels) {
      return (tester) async {
        await tester.pumpAndSettle();
        for (final label in labels) {
          await tester.tap(find.text(label).last);
          await tester.pumpAndSettle();
        }
      };
    }

    _screenshot(
      '8_calendar',
      home: const HomeScreen(),
      seed: _seedTeam,
      beforeScreenshot: open(['Calendar']),
    );
    _screenshot(
      '9_plans',
      home: const HomeScreen(),
      seed: _seedTeam,
      beforeScreenshot: open(['Plans']),
    );
    _screenshot(
      '10_team',
      home: const HomeScreen(),
      seed: _seedTeam,
      beforeScreenshot: open(['Team']),
    );
    _screenshot(
      '11_session',
      home: const HomeScreen(),
      seed: _seedTeam,
      beforeScreenshot: open(['Bench press']),
    );

    _screenshot(
      '12_exit_session',
      home: const HomeScreen(),
      seed: _seedTeam,
      beforeScreenshot: (tester) async {
        await open(['Continue'])(tester);
        await tester.tap(find.byTooltip('Exit workout'));
        await tester.pumpAndSettle();
      },
    );
    for (final (name, waited, stops) in [
      ('13_trial_start_list', null, 0),
      ('14_trial_clocks', 80.s, 2),
      ('15_trial_results', 200.s, 5),
    ]) {
      _screenshot(
        name,
        home: const HomeScreen(),
        seed: _seedTrial,
        beforeScreenshot: (tester) async {
          await tester.pumpAndSettle();
          await tester.tap(find.text('Continue'));
          await pumpPage(tester);
          if (waited == null) return;
          await tester.tap(find.text('Start'));
          await tester.pump(waited);
          for (final athlete in _trialTeam.take(stops)) {
            await tester.tap(find.textContaining(athlete).first);
            await tester.pump(1730.ms);
          }
          await tester.pump();
        },
      );
    }
    _screenshot(
      '16_trial_editor',
      home: const WorkoutEditorWidget(
        plan: Workout(
          id: 1,
          name: 'Bay loop trials',
          parts: [
            Prepare(Duration(seconds: 5), id: 1),
            TimeTrialBlock(id: 3, distanceId: 1, startMode: .handicap),
            Finish(null, id: 2),
          ],
        ),
      ),
      seed: _seedTrial,
    );
    _screenshot(
      '17_athlete_session',
      home: const HomeScreen(),
      loadData: _athleteData,
      beforeScreenshot: open(['Second trial']),
    );
    _screenshot(
      '18_athlete_progress',
      home: const HomeScreen(),
      loadData: _athleteData,
      beforeScreenshot: open(['Progress']),
    );
    _screenshot(
      '2_editor',
      home: const WorkoutEditorWidget(),
      beforeScreenshot: (tester) async {
        Future<void> add(String label) async {
          await tester.tap(find.text('Add').first);

          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          await tester.tap(find.text(label).last);

          await tester.pumpAndSettle();
        }

        await add('Work');
        await add('Group');
        await add('Work');
        await add('Rest');
        await add('Group');
        await add('Work');
      },
    );
    _screenshot(
      '7_workout_repetition',
      home: WorkoutScreen(
        workout: Workout(
          name: 'NewWorkout',
          parts: [
            WorkoutPartGroup(
              id: 1,
              repeat: 4,
              children: [
                RepetitionBlock(
                  id: 2,
                  name: 'Bench press',
                  reps: 10,
                  tempo: 3.s,
                  note: '60 kg',
                ),
              ],
            ),
          ],
        ),
      ),
      beforeScreenshot: (tester) async {
        await tester.pump(8.s);
      },
    );

    _screenshot(
      '3_workout_prepare',
      home: WorkoutScreen(
        workout: Workout(
          name: 'NewWorkout',
          parts: [
            Prepare(5.s),
          ],
        ),
      ),
      beforeScreenshot: (tester) async {
        await tester.pump(2.s);
      },
    );
    _screenshot(
      '4_workout_work',
      home: WorkoutScreen(
        workout: Workout(
          name: 'NewWorkout',
          parts: [
            Work(90.s),
          ],
        ),
      ),
      beforeScreenshot: (tester) async {
        await tester.pump(60.s);
      },
    );
    _screenshot(
      '5_workout_rest',
      home: WorkoutScreen(
        workout: Workout(
          name: 'NewWorkout',
          parts: [
            Rest(30.s),
          ],
        ),
      ),
      beforeScreenshot: (tester) async {
        await tester.pump(12.s);
      },
    );
    _screenshot(
      '6_workout_finish',
      home: const WorkoutScreen(
        workout: Workout(
          name: 'NewWorkout',
          parts: [
            Finish(null),
          ],
        ),
      ),
      beforeScreenshot: (tester) async {
        await tester.pump(8.s);
      },
    );
  });
}

const _trialTeam = ['Anna Kiss', 'Bence Nagy', 'Csaba Tóth', 'Dóra', 'Emma'];

/// What an athlete has, downloaded from the server of the team.
Future<AppData> _athleteData() async {
  FlutterSecureStorage.setMockInitialValues({});
  final server = FakeServer()..role = 'athlete';
  addTrialSessions(server);
  final host = await DataHost.open(
    local: memoryDatabase(),
    team: memoryDatabase(),
    online: ValueNotifier(true),
    httpClient: server.client,
  );
  await host.connect(
    await host.signIn(
      server: Uri.parse('https://team.example/evo/'),
      username: 'anna',
      password: 'titkos-jelszo',
    ),
    keepApart: false,
  );
  await host.data.sync!.sync();
  return host.data;
}

/// A running session that is at a time trial with a handicap.
Future<void> _seedTrial(AppData data) async {
  final athletes = [
    for (final name in [..._trialTeam.take(3), 'Dóra Szabó', 'Emma Varga'])
      await data.athletes.add(name),
  ];
  final distance = await data.distances.save(
    const TrialDistance(name: 'Bay loop', meters: 1850),
  );
  final id = await data.sessions.save(
    WorkoutSession(
      workout: Workout(
        name: 'Trials',
        parts: [
          TimeTrialBlock(
            id: 1,
            distanceId: distance,
            startMode: TrialStartMode.handicap,
          ),
        ],
      ),
      athleteIds: athletes,
    ),
  );
  await data.sessions.start(id);
}

/// A small team, with a session past, one left halfway and one to come.
Future<void> _seedTeam(AppData data) async {
  final athletes = [
    for (final name in ['Anna Kiss', 'Bence Nagy', 'Dóra Szabó'])
      await data.athletes.add(name),
  ];
  final coach = await data.coaches.add('Edit Kovács');
  final intervals = Workout(
    name: 'Intervals',
    parts: [
      Prepare(5.s, id: 1),
      WorkoutPartGroup(
        id: 3,
        repeat: 8,
        rest: Rest(90.s, id: -3),
        children: [Work(180.s, id: 4)],
      ),
      const Finish(null, id: 2),
    ],
  );
  final benchPress = Workout(
    name: 'Bench press',
    parts: [
      Prepare(5.s, id: 1),
      const RepetitionBlock(id: 3, reps: 10),
      const Finish(null, id: 2),
    ],
  );
  await data.workouts.save(intervals);
  await data.workouts.save(benchPress);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  Future<int> session(Workout workout, DateTime plannedAt) {
    return data.sessions.save(
      WorkoutSession(
        workout: workout,
        plannedAt: plannedAt,
        athleteIds: athletes,
        coachIds: [coach],
        note: 'Bring warm clothes.',
        weather: const Weather(
          condition: WeatherCondition.partlyCloudy,
          tempC: 4,
          windMs: 2.5,
          windDir: WindDirection.nw,
        ),
      ),
    );
  }

  final past = today.subtract(const Duration(days: 2, hours: -16));
  final pastId = await session(intervals, past);
  await withClock(Clock.fixed(past), () => data.sessions.start(pastId));
  await withClock(
    Clock.fixed(past.add(40.m)),
    () => data.sessions.finish(pastId),
  );
  final runningId = await session(intervals, today);
  await data.sessions.start(runningId);
  await data.sessions.saveProgress(
    runningId,
    WorkoutProgress(step: 3, elapsed: 40.s),
  );
  await session(benchPress, today.add(const Duration(days: 1, hours: 16)));
}

void _screenshot(
  String description, {
  required Widget home,
  Future<AppData> Function()? loadData,
  Future<void> Function(AppData data)? seed,
  Future<void> Function(WidgetTester tester)? beforeScreenshot,
}) {
  group(description, () {
    for (final goldenDevice in GoldenScreenshotDevices.values) {
      if (!goldenDevice.name.startsWith('android')) continue;

      testGoldens('for ${goldenDevice.name}', (tester) async {
        final device = goldenDevice.device;

        // 1️⃣ Pump the widget first
        final data = await loadData?.call() ?? memoryData();
        await seed?.call(data);
        await tester.pumpWidget(
          AppDataScope(
            data: data,
            child: ScreenshotApp.withConditionalTitlebar(
              device: device,
              title: 'EvoStream',
              theme: lightTheme,
              localizationsDelegates: localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: home,
            ),
          ),
        );

        // 2️⃣ Run any interactive steps (like tapping + bottom sheets)
        if (beforeScreenshot != null) {
          await beforeScreenshot(tester);
        }

        // 3️⃣ Preload images and fonts now
        await tester.loadAssets();

        // 4️⃣ Pump a final frame to render everything
        await tester.pumpAndSettle(const Duration(seconds: 1));

        // 5️⃣ Take the screenshot
        await tester.expectScreenshot(device, description);
      });
    }
  });
}
