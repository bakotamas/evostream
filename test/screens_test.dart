import 'package:evostream/data/app_data.dart';
import 'package:evostream/models/session/session_screen.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_screen.dart';
import 'package:evostream/screens/home_screen.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splice_ui/splice_ui.dart';

import 'pump_app.dart';

final intervals = Workout(
  name: 'Intervals',
  parts: [
    Prepare(5.s, id: 1),
    Work(60.s, id: 3),
    Rest(30.s, id: 4),
    const Finish(null, id: 2),
  ],
);

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<List<WorkoutSession>> sessionsOf(WidgetTester tester, AppData data) =>
      latest(tester, data.sessions.watchAll());

  testWidgets('athletes are added, renamed and archived', (tester) async {
    final data = await pumpApp(tester, const HomeScreen());
    await tap(tester, find.text('Team').last);
    expect(find.text('No athletes yet'), findsOneWidget);

    await tap(tester, find.text('New athlete'));
    await tester.enterText(find.byType(TextField), ' Anna ');
    await tap(tester, find.text('Save'));
    expect(find.text('Anna'), findsOneWidget);

    await tap(tester, find.text('Anna'));
    await tester.enterText(find.byType(TextField), 'Panna');
    await tap(tester, find.text('Save'));
    expect(find.text('Panna'), findsOneWidget);

    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Archive'));
    expect(find.text('Archived'), findsOneWidget);
    expect(
      (await latest(tester, data.athletes.watchAll())).single.archived,
      isTrue,
    );
  });

  testWidgets('a distance is added', (tester) async {
    final data = await pumpApp(tester, const HomeScreen());
    await tap(tester, find.text('Plans').last);
    await tap(tester, find.text('Distances'));
    await tap(tester, find.text('New distance'));
    await tester.enterText(find.byType(TextField).at(0), 'Bay loop');
    await tester.enterText(find.byType(TextField).at(1), '1850');
    await tester.enterText(find.byType(TextField).at(2), 'Left at the buoy');
    await tap(tester, find.text('Save'));

    expect(find.text('1850 m · Left at the buoy'), findsOneWidget);
    expect(
      (await latest(tester, data.distances.watchAll())).single.meters,
      1850,
    );
  });

  testWidgets('a plan is copied and deleted', (tester) async {
    final data = memoryData();
    await data.workouts.save(intervals);
    await pumpApp(tester, const HomeScreen(), data: data);
    await tap(tester, find.text('Plans').last);
    expect(find.text('01:35'), findsOneWidget);

    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Copy'));
    expect(find.text('Intervals (copy)'), findsOneWidget);

    await tap(tester, find.byTooltip('More').first);
    await tap(tester, find.text('Delete'));
    await tap(tester, find.text('Delete'));
    expect(find.text('Intervals'), findsNothing);
    expect(find.text('Intervals (copy)'), findsOneWidget);
  });

  testWidgets('a session is scheduled with its details', (tester) async {
    final data = memoryData();
    await data.workouts.save(intervals);
    final anna = await data.athletes.add('Anna');
    await data.athletes.add('Bence');
    final gone = await data.athletes.add('Csaba');
    await data.athletes.setArchived(gone, true);
    await pumpApp(tester, const HomeScreen(), data: data);

    await tap(tester, find.text('Schedule'));
    await tap(tester, find.text('Intervals'));
    expect(find.text('Start'), findsNothing);

    await tap(tester, find.byType(MultiSelectField<int>).first);
    expect(find.text('Csaba'), findsNothing);
    await tap(tester, find.text('Anna'));
    await tap(tester, find.text('OK'));
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(TextInputField, 'Note'),
        matching: find.byType(TextField),
      ),
      'Warm clothes',
    );
    await tap(tester, find.byType(SelectField<WeatherCondition?>));
    await tap(tester, find.text('Snow'));
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(NumberField, 'Temperature'),
        matching: find.byType(TextField),
      ),
      '-3',
    );
    await tap(tester, find.text('Save'));

    expect(find.byType(SessionScreen), findsNothing);
    expect(find.text('Upcoming'), findsOneWidget);
    final session = (await sessionsOf(tester, data)).single;
    expect(session.status, SessionStatus.planned);
    expect(session.plannedAt!.isAfter(DateTime.now()), isTrue);
    expect(session.athleteIds, [anna]);
    expect(session.note, 'Warm clothes');
    expect(session.weather!.condition, WeatherCondition.snow);
    expect(session.weather!.tempC, -3);

    // It is in the calendar as well.
    await tap(tester, find.text('Calendar'));
    expect(find.textContaining('Intervals'), findsWidgets);
  });

  testWidgets('a session is left, continued and finished', (tester) async {
    final data = memoryData();
    await data.workouts.save(intervals);
    await pumpApp(tester, const HomeScreen(), data: data);
    await tap(tester, find.text('Plans').last);
    await tester.tap(find.byTooltip('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.text('Start'));
    await pumpPage(tester);
    expect(find.byType(WorkoutScreen), findsOneWidget);
    expect(
      (await sessionsOf(tester, data)).single.status,
      SessionStatus.running,
    );

    await tester.tap(find.byTooltip('Next'));
    await pumpPage(tester);
    expect(find.text('WORK'), findsOneWidget);

    // The details are at hand meanwhile, and do not disturb the workout.
    await tester.tap(find.byTooltip('Session details'));
    await pumpPage(tester);
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(TextInputField, 'Note'),
        matching: find.byType(TextField),
      ),
      'Good pace',
    );
    await tester.tap(find.text('Save'));
    await pumpPage(tester);
    expect(find.text('WORK'), findsOneWidget);

    await tester.tap(find.byTooltip('Exit workout'));
    await pumpPage(tester);
    await tester.tap(find.text('Continue later'));
    await tester.pumpAndSettle();

    await tap(tester, find.text('Sessions').last);
    expect(find.text('In progress'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await pumpPage(tester);
    // Where it was left, and waiting.
    expect(find.text('WORK'), findsOneWidget);
    expect(find.byTooltip('Resume'), findsOneWidget);

    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    await tester.tap(find.byTooltip('Next'));
    await pumpPage(tester);
    expect(find.text('FINISH'), findsOneWidget);
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();

    expect(find.text('Past'), findsOneWidget);
    final session = (await sessionsOf(tester, data)).single;
    expect(session.status, SessionStatus.finished);
    expect(session.note, 'Good pace');
  });

  testWidgets('a session can be finished early, and deleted', (tester) async {
    final data = memoryData();
    final id = await data.sessions.save(WorkoutSession(workout: intervals));
    await data.sessions.start(id);
    await pumpApp(tester, const HomeScreen(), data: data);
    await tester.tap(find.text('Continue'));
    await pumpPage(tester);
    await tester.tap(find.byTooltip('Exit workout'));
    await pumpPage(tester);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(
      (await sessionsOf(tester, data)).single.status,
      SessionStatus.finished,
    );

    await tap(tester, find.text('Intervals'));
    expect(find.text('Continue'), findsNothing);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.text('Delete'));
    expect(await sessionsOf(tester, data), isEmpty);
    expect(find.text('No sessions yet'), findsOneWidget);
  });
}
