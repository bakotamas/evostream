import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/workout/duration_picker.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_part_label.dart';
import 'package:evostream/models/workout/workout_screen.dart';
import 'package:evostream/models/workout/workout_step.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// Every step is held in memory while the workout runs, and nested repeats
/// multiply fast.
const maxWorkoutSteps = 10000;

/// Edits a new workout on a page of its own, or only the times and repeats of
/// a [preset] in place.
class WorkoutEditorWidget extends StatefulWidget {
  const WorkoutEditorWidget({
    this.preset,
    super.key,
  });

  /// Its parts need ids that differ.
  final List<WorkoutPart>? preset;

  @override
  State<WorkoutEditorWidget> createState() => _WorkoutEditorWidgetState();
}

class _WorkoutEditorWidgetState extends State<WorkoutEditorWidget> {
  late final bool _isPreset = widget.preset != null;

  late List<WorkoutPart> _parts = widget.preset ?? const [];
  SimpleWorkoutPart _prepare = Prepare(5.s, id: 1);
  SimpleWorkoutPart _finish = const Finish(null, id: 2);
  int _lastId = 2;

  int _newId() => ++_lastId;

  void _setParts(List<WorkoutPart> parts) => setState(() => _parts = parts);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final list = _PartListEditor(
      parts: _parts,
      onChanged: _setParts,
      newId: _isPreset ? null : _newId,
    );
    final startButton = Button(onPressed: _start, label: l10n.start);

    if (_isPreset) {
      return Column(
        crossAxisAlignment: .stretch,
        children: [
          list,
          Padding(
            padding: const .all(8),
            child: Align(alignment: .centerRight, child: startButton),
          ),
        ],
      );
    }

    return Scaffold(
      body: AppPage.fixed(
        title: l10n.newWorkout,
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const .all(4),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: .stretch,
                      children: [
                        _SimplePartEditor(
                          part: _prepare,
                          onChanged: (part) => setState(() => _prepare = part),
                        ),
                        list,
                        Padding(
                          padding: const .all(16),
                          child: Center(
                            child: _AddButton(
                              newId: _newId,
                              onAdded: (part) => _setParts([..._parts, part]),
                            ),
                          ),
                        ),
                        _SimplePartEditor(
                          part: _finish,
                          onChanged: (part) => setState(() => _finish = part),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const .all(8),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Button.flat(
                        onPressed: Navigator.of(context).pop,
                        label: l10n.cancel,
                      ),
                      startButton,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _start() {
    final l10n = AppLocalizations.of(context);
    final parts = [
      if (!_isPreset) _prepare,
      ..._parts,
      if (!_isPreset) _finish,
    ];

    final count = countSteps(parts);
    if (count > maxWorkoutSteps) {
      DialogBuilder(
        title: l10n.tooLongTitle,
        message: l10n.tooLongMessage(count, maxWorkoutSteps),
      ).alert(context);
      return;
    }

    final workout = Workout(name: l10n.newWorkout, parts: parts);
    Navigator.of(context)
      ..popUntil((route) => route.isFirst)
      ..push(
        MaterialPageRoute<void>(
          builder: (context) => WorkoutScreen(workout: workout),
        ),
      );
  }
}

/// The parts of a workout or of a group. Without [newId] parts cannot be
/// added, moved or removed.
class _PartListEditor extends StatelessWidget {
  const _PartListEditor({
    required this.parts,
    required this.onChanged,
    required this.newId,
  });

  final List<WorkoutPart> parts;
  final ValueChanged<List<WorkoutPart>> onChanged;
  final int Function()? newId;

  void _replace(int index, WorkoutPart part) {
    onChanged([...parts]..[index] = part);
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableTileList(
      onReorder: newId == null
          ? null
          : (from, to) {
              final moved = [...parts];
              moved.insert(to, moved.removeAt(from));
              onChanged(moved);
            },
      children: [
        for (final (index, part) in parts.indexed)
          KeyedSubtree(
            key: ValueKey(part.id),
            child: switch (part) {
              SimpleWorkoutPart _ => _SimplePartEditor(
                part: part,
                onChanged: (part) => _replace(index, part),
                onRemoved: _remover(index),
              ),
              WorkoutPartGroup _ => _GroupEditor(
                group: part,
                onChanged: (group) => _replace(index, group),
                onRemoved: _remover(index),
                newId: newId,
              ),
            },
          ),
      ],
    );
  }

  VoidCallback? _remover(int index) {
    if (newId == null) return null;
    return () => onChanged([...parts]..removeAt(index));
  }
}

class _SimplePartEditor extends StatelessWidget {
  const _SimplePartEditor({
    required this.part,
    required this.onChanged,
    this.onRemoved,
  });

  final SimpleWorkoutPart part;
  final ValueChanged<SimpleWorkoutPart> onChanged;
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography, :radii) = context.tokens;
    final color = part.getColor();
    final tone = colors.tone(color);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: .stretch,
        spacing: 4,
        children: [
          const SizedBox(),
          Container(
            width: 4,
            margin: const .symmetric(vertical: 8),
            decoration: ShapeDecoration(
              shape: radii.full.shape(),
              color: color,
            ),
          ),
          Expanded(
            child: Surface(
              type: .tonal,
              tone: tone,
              radius: radii.sm,
              padding: .zero,
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  _PartHeader(
                    label: part.label(l10n),
                    style: typography.md.black.c(tone.content),
                    tone: tone,
                    onRemoved: onRemoved,
                  ),
                  DurationPicker(
                    tone: tone,
                    initialDuration: part.duration,
                    onChanged: (duration) {
                      onChanged(part.withDuration(duration));
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(),
        ],
      ),
    ).padded(const .symmetric(vertical: 4));
  }
}

class _GroupEditor extends StatelessWidget {
  const _GroupEditor({
    required this.group,
    required this.onChanged,
    required this.onRemoved,
    required this.newId,
  });

  final WorkoutPartGroup group;
  final ValueChanged<WorkoutPartGroup> onChanged;
  final VoidCallback? onRemoved;
  final int Function()? newId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography, :radii) = context.tokens;
    final newId = this.newId;
    final rest = group.rest;
    final restTone = colors.tone(const Rest(null).getColor());

    return Container(
      margin: const .all(4),
      decoration: ShapeDecoration(
        shape: radii.sm.shape(
          side: BorderSide(color: colors.outline, width: 2),
        ),
        color: colors.background,
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          _PartHeader(
            label: group.label(l10n),
            style: typography.md.extraBold.c(colors.onSurfaceMuted),
            tone: colors.neutral,
            onRemoved: onRemoved,
          ),
          _PartListEditor(
            parts: group.children,
            onChanged: (children) {
              onChanged(group.copyWith(children: children));
            },
            newId: newId,
          ),
          if (newId != null)
            _AddButton(
              newId: newId,
              onAdded: (part) {
                onChanged(group.copyWith(children: [...group.children, part]));
              },
            ).centered().padded(const .all(8)),
          Divider(height: 1, color: colors.outline),
          Row(
            children: [
              Expanded(child: Text(l10n.rounds, style: typography.md)),
              QuantityStepper(
                value: group.repeat,
                min: 1,
                max: 999,
                size: .sm,
                tone: colors.neutral,
                semanticLabel: l10n.rounds,
                onChanged: (repeat) {
                  onChanged(group.copyWith(repeat: repeat));
                },
              ),
            ],
          ).padded(const .fromLTRB(8, 8, 8, 0)),
          Row(
            children: [
              Expanded(
                child: Text(l10n.restBetweenRounds, style: typography.md),
              ),
              ToggleSwitch(
                value: rest != null,
                tone: restTone,
                semanticLabel: l10n.restBetweenRounds,
                onChanged: (enabled) {
                  // The negative id of the group is one no other part has.
                  onChanged(
                    group.withRest(
                      enabled ? Rest(90.s, id: -group.id) : null,
                    ),
                  );
                },
              ),
            ],
          ).padded(const .symmetric(horizontal: 8)),
          if (rest != null)
            Surface(
              type: .tonal,
              tone: restTone,
              radius: radii.sm,
              padding: .zero,
              child: DurationPicker(
                tone: restTone,
                initialDuration: rest.duration,
                onChanged: (duration) {
                  onChanged(group.withRest(rest.withDuration(duration)));
                },
              ),
            ).padded(const .fromLTRB(4, 0, 4, 4)),
        ],
      ),
    );
  }
}

class _PartHeader extends StatelessWidget {
  const _PartHeader({
    required this.label,
    required this.style,
    required this.tone,
    required this.onRemoved,
  });

  final String label;
  final TextStyle style;
  final Tone tone;
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final onRemoved = this.onRemoved;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          if (onRemoved != null)
            Icon(Icons.drag_indicator, size: 20, color: tone.content)
          else
            const SizedBox(width: 8),
          Expanded(child: Text(label.toUpperCase(), style: style)),
          if (onRemoved != null)
            Button.icon(
              icon: Icons.close,
              size: .sm,
              tone: tone,
              tooltip: AppLocalizations.of(context).remove,
              onPressed: onRemoved,
            ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.newId, required this.onAdded});

  final int Function() newId;
  final ValueChanged<WorkoutPart> onAdded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Button.tonal(
      size: .sm,
      label: l10n.add,
      icon: Icons.add,
      onPressed: () async {
        final id = newId();
        final parts = [
          Work(90.s, id: id),
          Rest(90.s, id: id),
          WorkoutPartGroup(id: id, children: const []),
        ];
        final part = await showOptionPicker<WorkoutPart>(
          context,
          choices: [
            for (final part in parts)
              Choice(
                part,
                part.label(l10n),
                tileContent: TileContent(
                  title: part.label(l10n),
                  leading: CircleBox(
                    size: 12,
                    color: switch (part) {
                      SimpleWorkoutPart _ => part.getColor(),
                      WorkoutPartGroup _ => Colors.grey,
                    },
                  ),
                ),
              ),
          ],
        );
        if (part != null) onAdded(part);
      },
    );
  }
}
