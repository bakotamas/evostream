import 'package:collection/collection.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/distance_screen.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/models/workout/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// The distance of a time trial and the way it starts, in a plan and before a
/// run.
class TrialSettings extends StatefulWidget {
  const TrialSettings({
    required this.distanceId,
    required this.startMode,
    required this.defaultInterval,
    required this.tone,
    required this.onDistanceChanged,
    required this.onStartModeChanged,
    required this.onDefaultIntervalChanged,
    super.key,
  });

  final int? distanceId;
  final TrialStartMode startMode;
  final Duration defaultInterval;
  final Tone tone;
  final ValueChanged<TrialDistance?> onDistanceChanged;
  final ValueChanged<TrialStartMode> onStartModeChanged;
  final ValueChanged<Duration> onDefaultIntervalChanged;

  @override
  State<TrialSettings> createState() => _TrialSettingsState();
}

class _TrialSettingsState extends State<TrialSettings> {
  late final _distances = context.data.distances.watchAll();

  /// Picks one of [distances], none, or a new one made on the way.
  Future<void> _pickDistance(List<TrialDistance> distances) async {
    // No distance has this id.
    const newId = 0;
    final l10n = AppLocalizations.of(context);
    final repository = context.data.distances;
    final navigator = Navigator.of(context);

    final picked = await showOptionPickerResult<int?>(
      context,
      title: l10n.distance,
      selected: widget.distanceId,
      choices: [
        Choice(null, l10n.notSet),
        for (final distance in distances)
          if (!distance.archived || distance.id == widget.distanceId)
            Choice(
              distance.id,
              distance.label,
              subtitle: distance.description.nullIfEmpty,
            ),
        Choice(newId, l10n.newDistance, icon: Icons.add),
      ],
    );
    if (picked == null) return;

    var id = picked.value;
    if (id == newId) {
      id = await navigator.push(
        MaterialPageRoute<int>(builder: (context) => const DistanceScreen()),
      );
      if (id == null) return;
    }
    final distance = id == null ? null : await repository.find(id);
    if (mounted) widget.onDistanceChanged(distance);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = widget.tone;
    final labelStyle = context.tokens.typography.md.c(tone.content);

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 16,
          children: [
            Text(l10n.distance, style: labelStyle),
            Expanded(
              child: Align(
                alignment: .centerRight,
                child: StreamBuilder(
                  stream: _distances,
                  builder: (context, snapshot) {
                    final distances = snapshot.data ?? const [];
                    final distance = distances.firstWhereOrNull(
                      (distance) => distance.id == widget.distanceId,
                    );
                    return Button.outlined(
                      size: .sm,
                      tone: tone,
                      icon: Icons.straighten,
                      label: distance?.label ?? l10n.notSet,
                      onPressed: () => _pickDistance(distances),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        SegmentedField<TrialStartMode>(
          tone: tone,
          choices: [
            Choice(.mass, l10n.massStart),
            Choice(.handicap, l10n.handicapStart),
          ],
          initialValue: widget.startMode,
          onChanged: (mode) => widget.onStartModeChanged(mode!),
        ),
        if (widget.startMode == .handicap)
          Row(
            children: [
              Expanded(child: Text(l10n.defaultInterval, style: labelStyle)),
              DurationPicker(
                tone: tone,
                canBeEndless: false,
                initialDuration: widget.defaultInterval,
                onChanged: (interval) {
                  widget.onDefaultIntervalChanged(interval!);
                },
              ),
            ],
          ),
      ],
    );
  }
}
