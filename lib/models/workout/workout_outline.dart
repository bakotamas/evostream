import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_part_label.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// What a workout is made of, only to read.
class WorkoutOutline extends StatelessWidget {
  const WorkoutOutline({
    required this.parts,
    required this.distances,
    super.key,
  });

  final List<WorkoutPart> parts;

  /// Those the time trials may be on, by their ids.
  final Map<int, TrialDistance> distances;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final part in parts)
          // The end of every workout, nothing to do.
          if (part is! Finish || part.duration != null)
            _buildPart(context, part),
      ],
    );
  }

  Widget _buildPart(BuildContext context, WorkoutPart part) {
    final l10n = AppLocalizations.of(context);
    String time(Duration? duration) =>
        duration?.formatSecondsOrMs() ?? l10n.indeterminate;

    switch (part) {
      case SimpleWorkoutPart(:final duration):
        return _Row(part, title: part.label(l10n), value: time(duration));
      case RepetitionBlock(:final reps, :final tempo, :final note):
        return _Row(
          part,
          title: part.label(l10n),
          value: '${reps}x',
          details: [
            if (note.isNotEmpty) note,
            if (tempo != null) l10n.tempoValue(tempo.inSeconds),
          ],
        );
      case TimeTrialBlock(:final distanceId, :final startMode):
        final distance = distances[distanceId];
        return _Row(
          part,
          title: part.label(l10n),
          value: startMode == .mass ? l10n.massStart : l10n.handicapStart,
          details: [
            if (distance != null) ...[
              distance.label,
              if (distance.description.isNotEmpty) distance.description,
            ],
          ],
        );
      case WorkoutPartGroup(:final repeat, :final rest, :final children):
        final DesignTokens(:colors, :typography) = context.tokens;
        return Column(
          crossAxisAlignment: .stretch,
          children: [
            Text(
              '${repeat}x',
              style: typography.md.bold.c(colors.onSurface),
            ).padded(const .symmetric(vertical: 4)),
            Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: colors.outline, width: 2),
                ),
              ),
              padding: const .only(left: 12),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  WorkoutOutline(parts: children, distances: distances),
                  if (rest != null && repeat > 1)
                    _Row(
                      rest,
                      title: l10n.restBetweenRounds,
                      value: time(rest.duration),
                    ),
                ],
              ),
            ),
          ],
        );
    }
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.part, {
    required this.title,
    required this.value,
    this.details = const [],
  });

  final PlayablePart part;
  final String title;
  final String value;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final DesignTokens(:colors, :typography) = context.tokens;
    return Row(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        CircleBox(size: 12, color: part.getColor()).padded(const .only(top: 4)),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(title, style: typography.md.c(colors.onSurface)),
              for (final detail in details)
                Text(detail, style: typography.sm.c(colors.onSurfaceMuted)),
            ],
          ),
        ),
        Text(
          value,
          style: typography.md.bold.tabularFigures.c(colors.onSurface),
        ),
      ],
    ).padded(const .symmetric(vertical: 4));
  }
}
