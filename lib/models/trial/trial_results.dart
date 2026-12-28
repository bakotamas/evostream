import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// The entries of [run] in the order of their arrival, each with its own
/// time.
class TrialResults extends StatelessWidget {
  const TrialResults({required this.run, required this.names, super.key});

  final TrialRun run;

  /// The names of the athletes, by their ids.
  final Map<int, String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography) = context.tokens;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        Text(
          run.distance?.label ?? l10n.timeTrial,
          style: typography.lg.bold.c(colors.onSurface),
        ),
        for (final (index, entry) in run.ranking.indexed)
          Row(
            spacing: 8,
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  run.timeOf(entry) == null ? '–' : '${index + 1}.',
                  style: typography.md.bold.c(colors.onSurfaceMuted),
                ),
              ),
              Expanded(
                child: Text(
                  entry.label(names),
                  style: typography.md.c(colors.onSurface),
                ),
              ),
              Text(
                run.resultOf(entry, l10n),
                style: typography.md.bold.tabularFigures.c(
                  run.timeOf(entry) == null
                      ? colors.onSurfaceMuted
                      : colors.onSurface,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
