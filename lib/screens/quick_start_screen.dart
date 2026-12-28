import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_editor_screen.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

/// A simple interval timer that leaves no session behind.
class QuickStartScreen extends StatelessWidget {
  const QuickStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppPage(
        title: AppLocalizations.of(context).quickStart,
        padding: const .all(8),
        child: WorkoutEditorWidget(
          preset: [
            Prepare(5.s, id: 1),
            WorkoutPartGroup(
              id: 2,
              repeat: 10,
              rest: Rest(90.s, id: 3),
              children: [Work(90.s, id: 4)],
            ),
            const Finish(null, id: 5),
          ],
        ),
      ),
    );
  }
}
