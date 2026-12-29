import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/person/team_screen.dart';
import 'package:evostream/models/session/sessions_screen.dart';
import 'package:evostream/models/trial/progress_screen.dart';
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
    final pages = [
      (Icons.event, l10n.sessions, const SessionsScreen()),
      if (context.data.isCoach) ...[
        (Icons.list_alt, l10n.plans, const PlansScreen()),
        (Icons.groups, l10n.team, const TeamScreen()),
      ] else
        (Icons.show_chart, l10n.progress, const ProgressScreen()),
      (Icons.settings, l10n.settings, const SettingsScreen()),
    ];
    return AppShell(
      destinations: [
        for (final (icon, label, _) in pages)
          AppDestination(icon: icon, label: label, primary: true),
      ],
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      body: pages[_index].$3,
    );
  }
}
