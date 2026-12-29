import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:evostream/components/data_host_scope.dart';
import 'package:evostream/data/data_host.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // They are in different files.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final host = await DataHost.open(
    local: AppDatabase(),
    team: AppDatabase.team(),
    online: ConnectivityNotifier.fromStream(
      Connectivity().onConnectivityChanged.map(
        (results) => !results.contains(ConnectivityResult.none),
      ),
    ),
  );
  runApp(DataHostScope(host: host, child: const MainApp()));
}

const _brandColor = Color(0xFF7B3F73);

final lightTheme = _buildTheme(Brightness.light);
final darkTheme = _buildTheme(Brightness.dark);

ThemeData _buildTheme(Brightness brightness) {
  return DesignTokens.fromSeed(
    primary: _brandColor,
    brightness: brightness,
  ).toThemeData();
}

const localizationsDelegates = [
  Translator.delegate,
  ...AppLocalizations.localizationsDelegates,
];

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EvoStream',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
      theme: lightTheme,
      darkTheme: darkTheme,
      localizationsDelegates: localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
