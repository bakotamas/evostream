import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:evostream/components/data_host_scope.dart';
import 'package:evostream/data/data_host.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/main.dart';
import 'package:evostream/models/server/accounts_screen.dart';
import 'package:evostream/models/server/join_screen.dart';
import 'package:evostream/models/session/session_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:splice_ui/splice_ui.dart';

import 'fake_server.dart';
import 'pump_app.dart';

void main() {
  late FakeServer server;
  late DataHost host;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeServer();
  });

  AppDatabase open() => AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );

  /// Starts the app as on the phone, and opens the settings.
  Future<void> start(
    WidgetTester tester, {
    List<String> athletes = const [],
  }) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    host = await DataHost.open(
      local: open(),
      team: open(),
      online: ValueNotifier(true),
      httpClient: server.client,
    );
    for (final name in athletes) {
      await host.data.athletes.add(name);
    }
    await tester.pumpWidget(DataHostScope(host: host, child: const MainApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String label, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(TextInputField, label),
        matching: find.byType(TextField),
      ),
      text,
    );
    await tester.pumpAndSettle();
  }

  Future<void> join(WidgetTester tester, {String? password}) async {
    await tap(tester, find.text('Join a team'));
    await fill(tester, 'Address of the server', 'team.example/evo');
    await fill(tester, 'Username', 'edzo');
    await fill(tester, 'Password', password ?? 'titkos-jelszo');
    await tester.tap(find.text('Join'));
    // The progress goes on behind the question what to upload.
    await pumpPage(tester);
  }

  /// Ends the timers before the widgets are checked.
  Future<void> stop(WidgetTester tester) async {
    await host.data.sync?.stop();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('joining a team, and leaving it', (tester) async {
    await start(tester, athletes: ['Anna']);
    await join(tester);
    expect(find.text('Upload what you have so far?'), findsOneWidget);
    await tap(tester, find.text('Upload'));

    // The app started over.
    expect(find.byType(JoinScreen), findsNothing);
    expect(server.records.values.single['data'], {
      'name': 'Anna',
      'archived': false,
    });
    expect(find.byTooltip('In sync'), findsOneWidget);
    await tap(tester, find.text('Settings').last);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('In sync'), findsOneWidget);

    await tap(tester, find.text('Log out'));
    await tap(tester, find.text('Log out').last);
    expect(host.data.sync, isNull);
    await tap(tester, find.text('Settings').last);
    expect(find.text('Join a team'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a wrong password leaves the form as it is', (tester) async {
    await start(tester);
    await join(tester, password: 'something');
    expect(find.text('Wrong username or password.'), findsOneWidget);
    expect(find.text('team.example/evo'), findsOneWidget);
    expect(host.data.sync, isNull);
    await stop(tester);
  });

  group('an athlete', () {
    setUp(() => server.role = 'athlete');

    testWidgets('only reads the sessions, and sees their own times', (
      tester,
    ) async {
      addTrialSessions(server);
      await start(tester);
      await join(tester);
      await tester.pumpAndSettle();

      expect(find.text('Plans'), findsNothing);
      expect(find.text('Team'), findsNothing);
      expect(find.text('Schedule'), findsNothing);
      expect(find.text('Quick start'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      // It runs on the phone of the coach.
      expect(find.text('In progress'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);

      await tap(tester, find.text('Second trial'));
      expect(find.byType(SessionDetailsScreen), findsOneWidget);
      expect(find.text('Bay loop (1850 m)'), findsNWidgets(2));
      // Started a minute after the run, whose first starter is not known.
      expect(find.text('7:30.00'), findsOneWidget);
      expect(find.text('Anna, Bence'), findsOneWidget);
      expect(find.text('Warm clothes'), findsOneWidget);
      expect(
        find.text('Snow · -2 °C · Wind: 2.5 m/s, north-west'),
        findsOneWidget,
      );
      expect(find.text('Left at the buoy'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tap(tester, find.text('Progress').last);
      expect(find.byType(CollapsibleSection), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byType(StatTile).first,
          matching: find.text('7:30.00'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<BarChart>(find.byType(BarChart))
            .entries
            .map(
              (entry) => entry.value,
            ),
        [8, 7.5],
      );
      expect(find.text('Anna + Bence'), findsOneWidget);

      await tap(tester, find.text('Settings').last);
      await tap(tester, find.text('Accounts and devices'));
      expect(find.byType(AccountsScreen), findsOneWidget);
      expect(find.byType(ErrorState), findsNothing);
      expect(server.requests, isNot(contains('invites')));
      expect(server.requests, isNot(contains('sync/push')));
      await stop(tester);
    });

    testWidgets('leaves what is on the device out of the team', (
      tester,
    ) async {
      await start(tester, athletes: ['Zoe']);
      await join(tester);
      expect(find.text('Upload'), findsNothing);
      await tap(tester, find.text('OK'));
      expect(host.data.isCoach, isFalse);
      expect(server.records, isEmpty);
      expect(find.text('No sessions yet'), findsOneWidget);
      await tap(tester, find.text('Progress').last);
      expect(find.text('No times yet'), findsOneWidget);

      await tap(tester, find.text('Settings').last);
      await tap(tester, find.text('Log out'));
      await tap(tester, find.text('Log out').last);
      await tap(tester, find.text('Team').last);
      expect(find.text('Zoe'), findsOneWidget);
      await stop(tester);
    });

    testWidgets('cannot update the server', (tester) async {
      await start(tester);
      await join(tester);
      server.error = 'migration_needed';
      await host.data.sync!.sync();
      await tap(tester, find.text('Settings').last);
      expect(find.textContaining('database has to be updated'), findsOneWidget);
      expect(find.text('Update'), findsNothing);
      await stop(tester);
    });
  });

  testWidgets('a pasted invite fills in the address and the code', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Join a team'));
    await fill(
      tester,
      'Address of the server',
      'https://team.example/evo/?code=ABCDE-12345',
    );
    expect(find.text('https://team.example/evo/'), findsOneWidget);
    expect(find.text('ABCDE-12345'), findsOneWidget);
    await fill(tester, 'Choose a username', 'edzo');
    await fill(tester, 'Choose a password', 'titkos-jelszo');
    await tap(tester, find.text('Join'));
    expect(host.data.sync, isNotNull);
    expect(server.requests, contains('join'));
    await stop(tester);
  });

  testWidgets('changes wait offline, and a lost login is renewed', (
    tester,
  ) async {
    await start(tester);
    await join(tester);
    server.tokens.clear();
    await tap(tester, find.text('Team').last);
    await host.data.athletes.add('Anna');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(server.records, isEmpty);

    // The indicator leads to the login.
    await tap(tester, find.text('1'));
    expect(find.byType(JoinScreen), findsOneWidget);
    await fill(tester, 'Password', 'titkos-jelszo');
    await tap(tester, find.text('Log in'));
    expect(find.byType(JoinScreen), findsNothing);
    expect(server.records, hasLength(1));
    await stop(tester);
  });

  testWidgets('an invite is shown as a QR code', (tester) async {
    await start(tester, athletes: ['Anna']);
    await join(tester);
    await tap(tester, find.text('Upload'));
    await tap(tester, find.text('Team').last);
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Invite to the app'));
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('ABCDE-12345'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('accounts are listed with their devices', (tester) async {
    Map<String, dynamic> device(int id, {bool current = false}) => {
      'id': id,
      'name': 'Phone $id',
      'createdAt': 0,
      'usedAt': 0,
      'current': current,
    };
    server.accounts.addAll([
      {
        ...server.user,
        'devices': [device(1, current: true), device(2)],
      },
      {
        ...server.user,
        'id': 2,
        'name': 'Anna',
        'role': 'athlete',
        'devices': <Object>[],
      },
    ]);
    await start(tester);
    await join(tester);
    await tap(tester, find.text('Settings').last);
    await tap(tester, find.text('Accounts and devices'));
    expect(find.byType(AccountsScreen), findsOneWidget);
    expect(find.text('This device'), findsOneWidget);
    expect(find.byTooltip('Sign out'), findsOneWidget);
    // Nobody can remove their own account.
    expect(find.byTooltip('More'), findsOneWidget);
    server.requests.clear();
    await tap(tester, find.byTooltip('More'));
    await tap(tester, find.text('Remove account'));
    await tap(tester, find.text('Remove'));
    expect(server.requests, ['devices', 'devices', 'invites']);
    await stop(tester);
  });
}
