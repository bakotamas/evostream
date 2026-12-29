import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Empty data in memory, closed at the end of the test.
AppData memoryData() => AppData(memoryDatabase());

AppDatabase memoryDatabase() {
  // Each has a database of its own in memory.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      // Otherwise a timer outlives the widgets.
      closeStreamsSynchronously: true,
    ),
  );
  // Not awaited: it goes on in the fake time of the test, which is over.
  addTearDown(() => unawaited(db.close()));
  return db;
}

/// Shows [page] as if it was opened in the app, over an empty page.
Future<AppData> pumpApp(
  WidgetTester tester,
  Widget page, {
  AppData? data,
  String locale = 'en',
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final appData = data ?? memoryData();
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    AppDataScope(
      data: appData,
      child: MaterialApp(
        navigatorKey: navigator,
        theme: lightTheme,
        locale: Locale(locale),
        localizationsDelegates: localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    ),
  );
  navigator.currentState!.push(
    MaterialPageRoute<void>(builder: (context) => page),
  );
  await tester.pumpAndSettle();
  return appData;
}

/// What [stream] gives now. Awaiting its `first` would wait for a cancel that
/// completes outside the fake time of the test, and never return.
Future<T> latest<T>(WidgetTester tester, Stream<T> stream) async {
  late T value;
  final subscription = stream.listen((data) => value = data);
  await tester.pump();
  unawaited(subscription.cancel());
  return value;
}

/// Pumps past a page transition, where an animation on the page never ends.
Future<void> pumpPage(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}
