import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/main.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_editor_screen.dart';
import 'package:evostream/models/workout/workout_screen.dart';
import 'package:evostream/screens/home_screen.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splice_ui/splice_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget home, {String? locale}) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme,
        locale: Locale(locale ?? 'en'),
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<Workout> start(WidgetTester tester) async {
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(1.s);
    return tester.widget<WorkoutScreen>(find.byType(WorkoutScreen)).workout;
  }

  /// Taps the [at]th Add button and picks [label].
  Future<void> add(WidgetTester tester, String label, {int at = 0}) async {
    await tester.tap(find.widgetWithText(Button, 'Add').at(at));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a group is edited as a tree', (tester) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Group');
    // The button of the group comes before that of the workout.
    await add(tester, 'Work');
    await tester.tap(find.byType(ToggleSwitch));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(QuantityStepper),
        matching: find.byWidgetPredicate(
          (w) => w is Icon && w.icon == IconTokens.defaults.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await add(tester, 'Rest', at: 1);

    final parts = (await start(tester)).parts;
    expect(parts, hasLength(4));
    expect(parts.first, isA<Prepare>());
    expect(parts[2], isA<Rest>());
    expect(parts.last, isA<Finish>());
    final group = parts[1] as WorkoutPartGroup;
    expect(group.repeat, 2);
    expect(group.rest?.duration, 90.s);
    expect(group.children.single, isA<Work>());
  });

  testWidgets('a repetition block is edited and done', (tester) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Repetitions');
    final fields = find.byType(TextInputField);
    await tester.enterText(fields.first, 'Bench press');
    await tester.pump();
    await tester.enterText(fields.last, '60 kg');
    await tester.pump();
    final increase = find.descendant(
      of: find.byType(QuantityStepper),
      matching: find.byWidgetPredicate(
        (w) => w is Icon && w.icon == IconTokens.defaults.add,
      ),
    );
    await tester.tap(increase);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ToggleSwitch));
    await tester.pumpAndSettle();
    await tester.tap(increase.last);
    await tester.pumpAndSettle();

    final block = (await start(tester)).parts[1] as RepetitionBlock;
    expect(block.name, 'Bench press');
    expect(block.reps, 11);
    expect(block.tempo, 4.s);
    expect(block.note, '60 kg');

    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    await tester.pump(1.s);
    expect(find.text('BENCH PRESS'), findsOneWidget);
    expect(find.text('60 kg'), findsOneWidget);
    expect(find.text('1/11'), findsOneWidget);
    expect(find.text('4 s / rep'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(1.s);
    expect(find.text('FINISH'), findsOneWidget);
  });

  testWidgets('a repetition block without a tempo shows the reps to do', (
    tester,
  ) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Repetitions');
    final block = (await start(tester)).parts[1] as RepetitionBlock;
    expect(block.tempo, isNull);

    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    await tester.pump(1.s);
    expect(find.text('10x'), findsOneWidget);
    expect(find.text('REPETITIONS'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a typed time counts without leaving the field', (tester) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Work');
    await tester.enterText(find.byType(TextField).at(2), '3');
    await tester.enterText(find.byType(TextField).at(3), '20');

    final work = (await start(tester)).parts[1] as Work;
    expect(work.duration, 200.s);
  });

  testWidgets('a time can be left open', (tester) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Work');
    await tester.tap(find.byIcon(Icons.all_inclusive).at(1));
    await tester.pumpAndSettle();

    final work = (await start(tester)).parts[1] as Work;
    expect(work.duration, isNull);
  });

  testWidgets('parts move within a nested group only', (tester) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Group');
    await add(tester, 'Work');
    await add(tester, 'Rest');

    final handles = find.byIcon(Icons.drag_indicator);
    final gesture = await tester.startGesture(tester.getCenter(handles.at(1)));
    await tester.pump(kLongPressTimeout + 100.ms);
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(20.ms);
    }
    await gesture.up();
    await tester.pumpAndSettle();

    final group = (await start(tester)).parts[1] as WorkoutPartGroup;
    expect(group.children, [isA<Rest>(), isA<Work>()]);
  });

  testWidgets('a part can be removed', (tester) async {
    await pump(tester, const WorkoutEditorWidget());
    await add(tester, 'Work');
    await add(tester, 'Rest');
    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();

    final parts = (await start(tester)).parts;
    expect(parts, [isA<Prepare>(), isA<Rest>(), isA<Finish>()]);
  });

  testWidgets('refuses a workout of too many steps', (tester) async {
    await pump(
      tester,
      WorkoutEditorWidget(
        preset: [
          WorkoutPartGroup(
            id: 1,
            repeat: 999,
            children: [
              WorkoutPartGroup(
                id: 2,
                repeat: 999,
                children: [Work(1.s, id: 3)],
              ),
            ],
          ),
        ],
      ).inScaffold,
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('The workout is too long'), findsOneWidget);
    expect(find.byType(WorkoutScreen), findsNothing);
  });

  testWidgets('quick start runs and can be left', (tester) async {
    await pump(tester, const HomeScreen(), locale: 'hu');
    await tester.tap(find.text('Indítás'));
    await tester.pump();
    await tester.pump(1.s);
    expect(find.text('FELKÉSZÜLÉS'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    await tester.pump(1.s);
    expect(find.text('PIHENŐ'), findsOneWidget);
    await tester.tap(find.text('MUNKA'));
    await tester.pump();
    Navigator.of(tester.element(find.byType(Drawer))).pop();
    await tester.pump();
    await tester.pump(1.s);
    expect(find.text('1/10'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(1.s);
    await tester.tap(find.text('Kilépés'));
    await tester.pump();
    await tester.pump(1.s);
    await tester.pump(1.s);
    expect(find.byType(WorkoutScreen), findsNothing);
  });
}

extension on Widget {
  Widget get inScaffold => Scaffold(body: this);
}
