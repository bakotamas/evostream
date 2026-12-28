import 'package:evostream/components/editable_list.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/time_trial_controller.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/models/trial/trial_settings.dart';
import 'package:evostream/models/workout/duration_picker.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// Sets a run up before its start: the distance, the boats and when each of
/// them starts.
class TrialStartList extends StatelessWidget {
  const TrialStartList({
    required this.trial,
    required this.names,
    super.key,
  });

  final TimeTrialController trial;

  /// The names of the athletes, by their ids.
  final Map<int, String> names;

  Future<void> _editGap(BuildContext context, TrialEntry entry) async {
    final gap = await showPickerSheet<Duration>(
      context,
      title: entry.label(names),
      initialValue: entry.gap ?? trial.run.defaultInterval,
      builder: (context, gap, onChanged) => DurationPicker(
        tone: context.tokens.colors.primary,
        canBeEndless: false,
        initialDuration: gap,
        onChanged: (gap) => onChanged(gap!),
      ).padded(const .all(16)),
    );
    if (gap != null) trial.setGap(entry, gap);
  }

  Future<void> _join(BuildContext context, TrialEntry entry) async {
    final others = await showMultiOptionPicker<TrialEntry>(
      context,
      title: entry.label(names),
      choices: [
        for (final other in trial.run.entries)
          if (other != entry) Choice(other, other.label(names)),
      ],
    );
    if (others != null && others.isNotEmpty) trial.join(entry, others);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final run = trial.run;
    final offsets = run.offsets;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        TrialSettings(
          distanceId: run.distance?.id,
          startMode: run.startMode,
          defaultInterval: run.defaultInterval,
          tone: context.tokens.colors.primary,
          onDistanceChanged: trial.setDistance,
          onStartModeChanged: trial.setStartMode,
          onDefaultIntervalChanged: trial.setDefaultInterval,
        ),
        if (run.entries.isEmpty)
          EmptyState(title: l10n.noStarters, description: l10n.noStartersHint)
        else
          ReorderableTileList(
            onReorder: trial.move,
            children: [
              for (final (index, entry) in run.entries.indexed)
                KeyedSubtree(
                  key: ObjectKey(entry),
                  child: _buildEntry(context, entry, index, offsets[index]),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildEntry(
    BuildContext context,
    TrialEntry entry,
    int index,
    Duration offset,
  ) {
    final l10n = AppLocalizations.of(context);
    final typography = context.tokens.typography;
    final run = trial.run;
    // The first one starts the run, so it has no gap before it.
    final hasGap = run.startMode == .handicap && index > 0;
    final gap = entry.gap;

    return Tile(
      title: entry.label(names),
      maxTitleLines: 2,
      subtitle: !hasGap
          ? null
          : gap == null
          ? l10n.gapDefault(run.defaultInterval.toStopwatchString(decimals: 0))
          : l10n.gapCustom(gap.toStopwatchString(decimals: 0)),
      leading: const Icon(Icons.drag_indicator),
      onTap: hasGap ? () => _editGap(context, entry) : null,
      trailing: Row(
        mainAxisSize: .min,
        children: [
          if (run.startMode == .handicap)
            Text(
              offset.toStopwatchString(decimals: 0),
              style: typography.md.bold.tabularFigures,
            ),
          MoreButton(
            entries: [
              if (hasGap)
                .action(
                  title: l10n.customGap,
                  icon: Icons.timer,
                  onSelected: () => _editGap(context, entry),
                ),
              if (hasGap && gap != null)
                .action(
                  title: l10n.resetGap,
                  icon: Icons.timer_off,
                  onSelected: () => trial.setGap(entry, null),
                ),
              .action(
                title: l10n.joinBoat,
                icon: Icons.group_add,
                enabled: run.entries.length > 1,
                onSelected: () => _join(context, entry),
              ),
              if (entry.athleteIds.length > 1)
                .action(
                  title: l10n.splitBoat,
                  icon: Icons.call_split,
                  onSelected: () => trial.split(entry),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
