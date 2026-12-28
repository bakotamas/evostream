import 'dart:math';

import 'package:evostream/components/editable_list.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/time_trial_controller.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// A clock for each entry of a run under way, to stop with a touch. Each
/// stays at its place, so that the hand finds it without looking.
class TrialClocks extends StatelessWidget {
  const TrialClocks({
    required this.trial,
    required this.names,
    required this.tone,
    super.key,
  });

  final TimeTrialController trial;

  /// The names of the athletes, by their ids.
  final Map<int, String> names;
  final Tone tone;

  static const _spacing = 8.0;
  static const _minHeight = 76.0;
  static const _maxHeight = 140.0;

  @override
  Widget build(BuildContext context) {
    final entries = trial.run.entries;
    return LayoutBuilder(
      builder: (context, constraints) {
        double heightIn(int columns) {
          final rows = (entries.length / columns).ceil();
          return (constraints.maxHeight + _spacing) / rows - _spacing;
        }

        // A touch that starts a scroll stops a clock, so it should not come
        // to scrolling.
        var columns = 1;
        while (columns < 3 && heightIn(columns) < _minHeight) {
          columns++;
        }
        return GridView(
          padding: .zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: _spacing,
            mainAxisSpacing: _spacing,
            mainAxisExtent: min(max(heightIn(columns), _minHeight), _maxHeight),
          ),
          children: [
            for (final entry in entries)
              _EntryClock(
                key: ObjectKey(entry),
                trial: trial,
                entry: entry,
                name: entry.label(names),
                tone: tone,
              ),
          ],
        );
      },
    );
  }
}

class _EntryClock extends StatelessWidget {
  const _EntryClock({
    required this.trial,
    required this.entry,
    required this.name,
    required this.tone,
    super.key,
  });

  final TimeTrialController trial;
  final TrialEntry entry;
  final String name;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: trial.tickNotifier,
      builder: _buildClock,
    );
  }

  Widget _buildClock(BuildContext context, _) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:typography, :radii) = context.tokens;
    final run = trial.run;
    final running = trial.isRunning(entry);
    final sinceStart = trial.elapsed - run.offsetOf(entry);
    final finish = entry.finish;

    final (status, time) = switch (entry) {
      TrialEntry(isDone: true) => (
        finish != null && entry.status == .ok
            ? '${run.ranking.indexOf(entry) + 1}.'
            : null,
        run.resultOf(entry, l10n),
      ),
      _ when running => (null, sinceStart.toStopwatchString(decimals: 1)),
      _ => (
        l10n.startsIn,
        // Reaches zero at the start, not a second before it.
        (-sinceStart + 999.ms).toStopwatchString(decimals: 0),
      ),
    };
    final color = running ? tone.content : tone.onSolid;

    return Stack(
      fit: .expand,
      children: [
        Semantics(
          container: true,
          button: running,
          onTap: running ? () => trial.stop(entry) : null,
          // The time counts from the moment the finger lands. A tap would
          // come later, and not at all from a wet finger that slips.
          child: Listener(
            onPointerDown: (_) => trial.stop(entry),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: radii.md.shape(),
                color: running
                    ? Colors.white
                    : entry.isDone
                    ? tone.content
                    : tone.solid,
              ),
              child: Column(
                mainAxisAlignment: .center,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: typography.md.semiBold.c(color),
                  ).padded(const .symmetric(horizontal: 32)),
                  FittedBox(
                    fit: .scaleDown,
                    child: Text(
                      [?status, time].join(' '),
                      style: typography.md
                          .fs(28)
                          .extraBold
                          .tabularFigures
                          .c(
                            color,
                          ),
                    ),
                  ).padded(const .symmetric(horizontal: 8)),
                ],
              ),
            ),
          ),
        ),
        // Not right after the touch, for a second one not to open the menu
        // over the other clocks.
        if (!running &&
            (finish == null ||
                trial.elapsed - finish > const Duration(seconds: 1)))
          Align(
            alignment: .topRight,
            child: MoreButton(
              tone: tone.copyWith(content: color),
              entries: [
                if (entry.isDone)
                  .action(
                    title: l10n.undo,
                    icon: Icons.undo,
                    onSelected: () => trial.undo(entry),
                  ),
                if (entry.status == .ok) ...[
                  .action(
                    title: l10n.didNotStart,
                    icon: Icons.person_off,
                    onSelected: () => trial.mark(entry, .didNotStart),
                  ),
                  if (entry.isDone)
                    .action(
                      title: l10n.didNotFinish,
                      icon: Icons.flag,
                      onSelected: () => trial.mark(entry, .didNotFinish),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
