import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/time_trial_controller.dart';
import 'package:evostream/models/trial/trial_clocks.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/models/trial/trial_results.dart';
import 'package:evostream/models/trial/trial_start_list.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// A run of a time trial in the workout: its start list, then its clocks,
/// then its results. Goes in a parent rebuilt on the changes of [trial].
class TrialView extends StatelessWidget {
  const TrialView({
    required this.trial,
    required this.names,
    required this.tone,
    required this.onStart,
    required this.onNext,
    super.key,
  });

  final TimeTrialController trial;

  /// The names of the athletes, by their ids.
  final Map<int, String> names;
  final Tone tone;
  final VoidCallback onStart;
  final VoidCallback onNext;

  Future<void> _reset(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final sure = await DialogBuilder(
      title: l10n.restartTrialTitle,
      message: l10n.restartTrialMessage,
      tone: context.tokens.colors.error,
    ).confirm(context, confirmLabel: l10n.restartTrial);
    if (sure) trial.reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typography = context.tokens.typography;
    final run = trial.run;

    Widget button(
      String label,
      IconData icon,
      VoidCallback? onPressed,
    ) {
      return Button.surface(
        label: label,
        icon: icon,
        backgroundColor: Colors.white,
        tone: tone,
        onPressed: onPressed,
      );
    }

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        if (trial.isMeasuring) ...[
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  run.distance?.label ?? l10n.timeTrial,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: typography.lg.bold.c(tone.content),
                ),
              ),
              ListenableBuilder(
                listenable: trial.tickNotifier,
                builder: (context, child) => Text(
                  trial.elapsed.isNegative
                      ? ''
                      : trial.elapsed.toStopwatchString(decimals: 0),
                  style: typography.lg.bold.tabularFigures.c(tone.content),
                ),
              ),
            ],
          ),
          Expanded(
            child: TrialClocks(trial: trial, names: names, tone: tone),
          ),
        ] else
          Expanded(
            child: Surface(
              padding: .zero,
              child: SingleChildScrollView(
                padding: const .all(12),
                child: trial.isStarted
                    ? TrialResults(run: run, names: names)
                    : TrialStartList(trial: trial, names: names),
              ),
            ),
          ),
        Wrap(
          alignment: .center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (trial.isStarted) ...[
              button(
                l10n.undo,
                Icons.undo,
                trial.canUndo ? trial.undoLast : null,
              ),
              button(l10n.restartTrial, Icons.replay, () => _reset(context)),
              if (run.isOver) button(l10n.next, Icons.skip_next, onNext),
            ] else
              button(
                l10n.start,
                Icons.play_arrow,
                run.entries.isEmpty ? null : onStart,
              ),
          ],
        ),
      ],
    ).padded(const .fromLTRB(8, 0, 8, 8));
  }
}
