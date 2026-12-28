import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_editor_screen.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const .symmetric(vertical: 16),
            child: Column(
              spacing: 8,
              children: [
                _SectionTitle(l10n.quickStart),
                Padding(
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
                _SectionTitle(l10n.customWorkout),
                Container(
                  padding: const .symmetric(horizontal: 16),
                  alignment: .centerRight,
                  child: Button(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const WorkoutEditorWidget(),
                        ),
                      );
                    },
                    label: l10n.create,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final DesignTokens(:colors, :typography) = context.tokens;
    return Container(
      padding: const .symmetric(horizontal: 16),
      alignment: .centerLeft,
      child: Text(
        text,
        style: typography.titleMd.black.c(colors.primary.content),
      ),
    );
  }
}
