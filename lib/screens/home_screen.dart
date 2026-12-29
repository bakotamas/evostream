import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/person/team_screen.dart';
import 'package:evostream/models/session/sessions_screen.dart';
import 'package:evostream/models/workout/plans_screen.dart';
import 'package:evostream/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppShell(
      destinations: [
        AppDestination(icon: Icons.event, label: l10n.sessions, primary: true),
        AppDestination(
          icon: Icons.list_alt,
          label: l10n.plans,
          primary: true,
        ),
        AppDestination(icon: Icons.groups, label: l10n.team, primary: true),
        AppDestination(
          icon: Icons.settings,
          label: l10n.settings,
          primary: true,
        ),
      ],
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      body: const [
        SessionsScreen(),
        PlansScreen(),
        TeamScreen(),
        SettingsScreen(),
      ][_index],
    );
  }
}
