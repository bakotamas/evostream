import 'package:collection/collection.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/workout/tree_line_part_painter.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_controller.dart';
import 'package:evostream/models/workout/workout_part_label.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// A row for each of [parts] and, below a group, for each part in it, its
/// rest last.
List<Widget> buildPartRows(
  List<WorkoutPart> parts,
  WorkoutController controller, {
  int indent = 0,
}) {
  return [
    for (final (index, part) in parts.indexed) ...[
      _PartRow(
        part: part,
        controller: controller,
        indent: indent,
        isLast: index == parts.length - 1,
      ),
      if (part is WorkoutPartGroup)
        ...buildPartRows(
          [...part.children, ?part.rest],
          controller,
          indent: indent + 1,
        ),
    ],
  ];
}

class _PartRow extends StatelessWidget {
  const _PartRow({
    required this.part,
    required this.controller,
    required this.indent,
    required this.isLast,
  });

  final WorkoutPart part;
  final WorkoutController controller;
  final int indent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final part = this.part;
    final row = Container(
      height: 48,
      color: part.id == controller.current?.id ? Colors.white12 : null,
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          for (var i = 0; i < indent; i++) const _TreeLine(.line),
          _TreeLine(isLast ? .endNode : .node),
          Expanded(
            child: switch (part) {
              PlayablePart _ => _PlayablePartContent(part),
              WorkoutPartGroup _ => _GroupContent(part, controller),
            },
          ),
        ],
      ),
    );
    if (part is! PlayablePart) return row;
    return InkWell(onTap: () => controller.move(part), child: row);
  }
}

class _TreeLine extends StatelessWidget {
  const _TreeLine(this.type);

  final TreeLineType type;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: .5,
      child: CustomPaint(painter: TreeLinePainter(type: type)),
    );
  }
}

class _PlayablePartContent extends StatelessWidget {
  const _PlayablePartContent(this.part);

  final PlayablePart part;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:typography, :radii) = context.tokens;
    final part = this.part;
    return Row(
      spacing: 8,
      children: [
        AspectRatio(
          aspectRatio: .5,
          child: CircleBox(size: 16, color: part.getColor()).centered(),
        ),
        Container(
          padding: const .symmetric(horizontal: 8, vertical: 2),
          decoration: ShapeDecoration(
            color: Colors.white12,
            shape: radii.sm.shape(),
          ),
          child: Text(
            switch (part) {
              RepetitionBlock(:final reps) => '${reps}x',
              SimpleWorkoutPart(:final duration) =>
                duration?.formatSecondsOrMs() ?? '∞',
              TimeTrialBlock _ => '∞',
            },
            style: typography.md.semiBold.c(Colors.white),
          ),
        ),
        Expanded(
          child: Text(
            part.label(l10n).toUpperCase(),
            maxLines: 1,
            overflow: .ellipsis,
            style: typography.md.c(Colors.grey.shade300),
          ),
        ),
      ],
    );
  }
}

class _GroupContent extends StatelessWidget {
  const _GroupContent(this.group, this.controller);

  final WorkoutPartGroup group;
  final WorkoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typography = context.tokens.typography;
    final tone = context.tokens.colors.neutral.copyWith(content: Colors.white);
    final round = controller.path.firstWhereOrNull(
      (round) => round.group.id == group.id,
    );
    return Row(
      spacing: 8,
      children: [
        AspectRatio(
          aspectRatio: .5,
          child: Stack(
            fit: .expand,
            children: [
              CustomPaint(painter: TreeLinePainter(type: .groupNode)),
              const Center(
                child: CircleBox(
                  size: 16,
                  border: BorderSide(color: Colors.white54, width: 4),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            '${group.repeat}x',
            style: typography.md.c(Colors.grey.shade300),
          ),
        ),
        if (round != null)
          Row(
            children: [
              Button.icon(
                icon: Icons.chevron_left,
                size: .sm,
                tone: tone,
                tooltip: l10n.previousRound,
                onPressed: () => controller.previousRound(group),
                onLongPress: () => controller.previousRound(group, reset: true),
              ),
              Text(
                '${round.index + 1} / ${group.repeat}',
                style: typography.sm.c(Colors.grey.shade300),
              ),
              Button.icon(
                icon: Icons.chevron_right,
                size: .sm,
                tone: tone,
                tooltip: l10n.nextRound,
                onPressed: () => controller.nextRound(group),
                onLongPress: () => controller.nextRound(group, reset: true),
              ),
            ],
          ).padded(const .symmetric(horizontal: 8)),
      ],
    );
  }
}
