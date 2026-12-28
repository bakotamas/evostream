import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:evostream/components/discard_guard.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/trial_settings.dart';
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

/// Edits [plan], or a new one, on a page of its own, or only the times and
/// repeats of a [preset] in place, to start it right away.
class WorkoutEditorWidget extends StatefulWidget {
  const WorkoutEditorWidget({
    this.preset,
    this.plan,
    super.key,
  });

  /// Its parts need ids that differ.
  final List<WorkoutPart>? preset;

  final Workout? plan;

  @override
  State<WorkoutEditorWidget> createState() => _WorkoutEditorWidgetState();
}

class _WorkoutEditorWidgetState extends State<WorkoutEditorWidget> {
  late final bool _isPreset = widget.preset != null;

  late List<WorkoutPart> _parts = widget.preset ?? const [];
  SimpleWorkoutPart _prepare = Prepare(5.s, id: 1);
  SimpleWorkoutPart _finish = const Finish(null, id: 2);
  int _lastId = 2;

  late String _name = widget.plan?.name ?? '';
  final _nameKey = GlobalKey<FormFieldState<String>>();
  final _nameFocus = FocusNode();

  /// The plan as it is stored, to tell whether it was changed.
  late final String _initial;

  @override
  void initState() {
    super.initState();
    if (widget.plan case Workout(:final parts)) {
      // Every plan is saved below, between these two.
      _prepare = parts.first as Prepare;
      _finish = parts.last as Finish;
      _parts = parts.sublist(1, parts.length - 1);
      _lastId = _highestId(parts);
    }
    _initial = jsonEncode(_plan);
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    super.dispose();
  }

  Workout get _plan => Workout(
    id: widget.plan?.id,
    name: _name.trim(),
    parts: [_prepare, ..._parts, _finish],
  );

  int _newId() => ++_lastId;

  int _highestId(List<WorkoutPart> parts) => parts.fold(0, (highest, part) {
    return [
      highest,
      part.id,
      if (part is WorkoutPartGroup) _highestId(part.children),
    ].max;
  });

  void _setParts(List<WorkoutPart> parts) => setState(() => _parts = parts);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final list = _PartListEditor(
      parts: _parts,
      onChanged: _setParts,
      newId: _isPreset ? null : _newId,
    );

    if (_isPreset) {
      return Column(
        crossAxisAlignment: .stretch,
        children: [
          list,
          Padding(
            padding: const .all(8),
            child: Align(
              alignment: .centerRight,
              child: Button(onPressed: _start, label: l10n.start),
            ),
          ),
        ],
      );
    }

    final page = Scaffold(
      body: AppPage.fixed(
        title: widget.plan == null ? l10n.newPlan : l10n.editPlan,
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
                        TextInputField(
                          key: _nameKey,
                          focusNode: _nameFocus,
                          label: l10n.name,
                          initialValue: _name,
                          textCapitalization: .sentences,
                          validator: FieldValidators.required(),
                          onChanged: (name) => setState(() => _name = name),
                        ).padded(const .fromLTRB(12, 8, 4, 12)),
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
                        onPressed: Navigator.of(context).maybePop,
                        label: l10n.cancel,
                      ),
                      Button(
                        onPressed: _save,
                        selfLoading: true,
                        label: l10n.save,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return DiscardGuard(
      hasChanges: jsonEncode(_plan) != _initial,
      child: page,
    );
  }

  /// Tells the user when [parts] are too many to run.
  bool _checkLength(List<WorkoutPart> parts) {
    final count = countSteps(parts);
    if (count <= maxWorkoutSteps) return true;

    final l10n = AppLocalizations.of(context);
    DialogBuilder(
      title: l10n.tooLongTitle,
      message: l10n.tooLongMessage(count, maxWorkoutSteps),
    ).alert(context);
    return false;
  }

  Future<void> _save() async {
    if (!_nameKey.currentState!.validate()) {
      _nameFocus.requestFocus();
      return;
    }
    final plan = _plan;
    if (!_checkLength(plan.parts)) return;

    await context.data.workouts.save(plan);
    if (mounted) Navigator.of(context).pop();
  }

  void _start() {
    if (!_checkLength(_parts)) return;

    final l10n = AppLocalizations.of(context);
    final workout = Workout(name: l10n.newWorkout, parts: _parts);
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
              RepetitionBlock _ => _RepetitionEditor(
                block: part,
                onChanged: (block) => _replace(index, block),
                onRemoved: _remover(index),
              ),
              TimeTrialBlock _ => _TimeTrialEditor(
                block: part,
                onChanged: (block) => _replace(index, block),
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
    return _PartCard(
      label: part.label(AppLocalizations.of(context)),
      color: part.getColor(),
      onRemoved: onRemoved,
      child: DurationPicker(
        tone: context.tokens.colors.tone(part.getColor()),
        initialDuration: part.duration,
        onChanged: (duration) => onChanged(part.withDuration(duration)),
      ),
    );
  }
}

class _RepetitionEditor extends StatelessWidget {
  const _RepetitionEditor({
    required this.block,
    required this.onChanged,
    required this.onRemoved,
  });

  final RepetitionBlock block;
  final ValueChanged<RepetitionBlock> onChanged;
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography) = context.tokens;
    final tone = colors.tone(block.getColor());
    final labelStyle = typography.md.c(tone.content);
    final tempo = block.tempo;

    return _PartCard(
      label: l10n.repetitions,
      color: block.getColor(),
      onRemoved: onRemoved,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 8,
        children: [
          TextInputField(
            dense: true,
            tone: tone,
            hint: l10n.exerciseName,
            initialValue: block.name,
            textCapitalization: .sentences,
            onChanged: (name) => onChanged(block.copyWith(name: name.trim())),
          ),
          Row(
            children: [
              Expanded(child: Text(l10n.reps, style: labelStyle)),
              QuantityStepper(
                value: block.reps,
                min: 1,
                max: 999,
                size: .sm,
                tone: tone,
                semanticLabel: l10n.reps,
                onChanged: (reps) => onChanged(block.copyWith(reps: reps)),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(child: Text(l10n.tempo, style: labelStyle)),
              ToggleSwitch(
                value: tempo != null,
                tone: tone,
                semanticLabel: l10n.tempo,
                onChanged: (enabled) {
                  onChanged(block.withTempo(enabled ? 3.s : null));
                },
              ),
            ],
          ),
          if (tempo != null)
            Row(
              children: [
                Expanded(child: Text(l10n.secondsPerRep, style: labelStyle)),
                QuantityStepper(
                  value: tempo.inSeconds,
                  min: 1,
                  max: 60,
                  size: .sm,
                  tone: tone,
                  semanticLabel: l10n.secondsPerRep,
                  onChanged: (seconds) => onChanged(block.withTempo(seconds.s)),
                ),
              ],
            ),
          TextInputField(
            dense: true,
            tone: tone,
            hint: l10n.exerciseNote,
            initialValue: block.note,
            textCapitalization: .sentences,
            onChanged: (note) => onChanged(block.copyWith(note: note.trim())),
          ),
        ],
      ).padded(const .fromLTRB(8, 0, 8, 8)),
    );
  }
}

class _TimeTrialEditor extends StatelessWidget {
  const _TimeTrialEditor({
    required this.block,
    required this.onChanged,
    required this.onRemoved,
  });

  final TimeTrialBlock block;
  final ValueChanged<TimeTrialBlock> onChanged;
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    return _PartCard(
      label: block.label(AppLocalizations.of(context)),
      color: block.getColor(),
      onRemoved: onRemoved,
      child: TrialSettings(
        distanceId: block.distanceId,
        startMode: block.startMode,
        defaultInterval: block.defaultInterval,
        tone: context.tokens.colors.tone(block.getColor()),
        onDistanceChanged: (distance) {
          onChanged(block.withDistance(distance?.id));
        },
        onStartModeChanged: (mode) {
          onChanged(block.copyWith(startMode: mode));
        },
        onDefaultIntervalChanged: (interval) {
          onChanged(block.copyWith(defaultInterval: interval));
        },
      ).padded(const .fromLTRB(8, 0, 8, 8)),
    );
  }
}

/// The frame of a part that is not a group, in its [color].
class _PartCard extends StatelessWidget {
  const _PartCard({
    required this.label,
    required this.color,
    required this.onRemoved,
    required this.child,
  });

  final String label;
  final Color color;
  final VoidCallback? onRemoved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final DesignTokens(:colors, :typography, :radii) = context.tokens;
    final tone = colors.tone(color);

    return Stack(
      children: [
        Positioned(
          left: 4,
          top: 8,
          bottom: 8,
          width: 4,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: radii.full.shape(),
              color: color,
            ),
          ),
        ),
        Surface(
          type: .tonal,
          tone: tone,
          radius: radii.sm,
          padding: .zero,
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              _PartHeader(
                label: label,
                style: typography.md.black.c(tone.content),
                tone: tone,
                onRemoved: onRemoved,
              ),
              child,
            ],
          ),
        ).padded(const .only(left: 12, right: 4)),
      ],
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
          RepetitionBlock(reps: 10, id: id),
          TimeTrialBlock(id: id),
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
                      PlayablePart _ => part.getColor(),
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
