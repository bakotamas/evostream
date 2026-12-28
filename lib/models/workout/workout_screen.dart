import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/session/session_recorder.dart';
import 'package:evostream/models/session/session_screen.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/time_trial_controller.dart';
import 'package:evostream/models/trial/trial_setup.dart';
import 'package:evostream/models/trial/trial_view.dart';
import 'package:evostream/models/workout/tree_line_part_painter.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_controller.dart';
import 'package:evostream/models/workout/workout_part_label.dart';
import 'package:evostream/models/workout/workout_part_widget.dart';
import 'package:evostream/models/workout/workout_step.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// The workout of a running session, paused where it was left, or from the
/// start.
Future<Route<void>> sessionWorkoutRoute(AppData data, int sessionId) async {
  final session = await data.sessions.find(sessionId);
  final progress = await data.sessions.progressOf(sessionId);
  return MaterialPageRoute(
    builder: (context) => WorkoutScreen(
      workout: session.workout,
      sessionId: sessionId,
      progress: progress,
    ),
  );
}

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({
    required this.workout,
    this.sessionId,
    this.progress,
    super.key,
  });

  final Workout workout;

  /// The running session the workout belongs to, if any.
  final int? sessionId;

  /// Where to go on from, paused. Without it the workout starts by itself.
  final WorkoutProgress? progress;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late final WorkoutController controller;
  SessionRecorder? _recorder;

  /// The step [_trial] is for, or is being loaded for.
  WorkoutStep? _trialStep;

  /// The time trial of the current step, null while there is none.
  TimeTrialController? _trial;

  /// The names of the athletes, by their ids.
  Map<int, String> _names = const {};

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => _trial?.resync());
    WakelockPlus.enable();
    controller = WorkoutController(
      workout: widget.workout,
      progress: widget.progress,
    );
    if (widget.sessionId case final sessionId?) {
      _recorder = SessionRecorder(
        sessionId: sessionId,
        controller: controller,
        sessions: context.data.sessions,
      );
      controller.stateNotifier.addListener(_updateTrial);
      _updateTrial();
    }
    if (widget.progress == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.play();
      });
    }
  }

  /// Opens the time trial of the current step, if it is one.
  Future<void> _updateTrial() async {
    final step = controller.currentStep;
    if (identical(step, _trialStep)) return;
    _trialStep = step;
    final left = _trial;
    if (left != null) {
      setState(() => _trial = null);
      // The page still listens to it until it is rebuilt.
      WidgetsBinding.instance.addPostFrameCallback((_) => left.dispose());
    }

    final block = step?.part;
    if (block is! TimeTrialBlock) return;
    final data = context.data;
    final sessionId = widget.sessionId!;
    final run = await trialRunOf(
      data,
      sessionId: sessionId,
      block: block,
      round: controller.occurrence,
    );
    final athletes = await data.athletes.getAll();
    if (!mounted || !identical(step, _trialStep)) return;
    setState(() {
      _names = {for (final athlete in athletes) athlete.id: athlete.name};
      _trial = TimeTrialController(
        run: run,
        onChanged: (run) => data.trials.save(sessionId, run),
      )..stateNotifier.addListener(() => setState(() {}));
    });
  }

  /// Takes over who takes part, after the details of the session were open.
  Future<void> _updateStarters() async {
    final trial = _trial;
    if (trial == null) return;
    final athletes = await athletesOf(context.data, widget.sessionId!);
    if (mounted && trial == _trial) trial.setAthletes(athletes);
  }

  @override
  dispose() {
    WakelockPlus.disable();
    _lifecycle.dispose();
    _trial?.dispose();
    _recorder?.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: WorkoutList(controller: controller),
      drawerEnableOpenDragGesture: !(_trial?.isMeasuring ?? false),
      body: WorkoutDisplay(
        controller: controller,
        recorder: _recorder,
        trial: _trial,
        names: _names,
        onDetailsClosed: _updateStarters,
      ),
    );
  }
}

class WorkoutDisplay extends StatefulWidget {
  const WorkoutDisplay({
    required this.controller,
    this.recorder,
    this.trial,
    this.names = const {},
    this.onDetailsClosed,
    super.key,
  });

  final WorkoutController controller;

  /// Null when the workout does not belong to a session.
  final SessionRecorder? recorder;

  /// Null when the current part is not a time trial, or it is being loaded.
  final TimeTrialController? trial;

  /// The names of the athletes, by their ids.
  final Map<int, String> names;
  final VoidCallback? onDetailsClosed;

  @override
  State<WorkoutDisplay> createState() => _WorkoutDisplayState();
}

class _WorkoutDisplayState extends State<WorkoutDisplay> {
  @override
  void initState() {
    super.initState();
    widget.controller.stateNotifier.addListener(update);
  }

  void update() => setState(() {});

  Future<void> _openDetails(SessionRecorder recorder) async {
    final session = await recorder.sessions.find(recorder.sessionId);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SessionScreen(session: session, inWorkout: true),
      ),
    );
    widget.onDetailsClosed?.call();
  }

  bool get _isMeasuring => widget.trial?.isMeasuring ?? false;

  /// Goes to another step with [move], but not from a running time trial
  /// without asking.
  Future<void> _leaveStep(VoidCallback move) async {
    if (_isMeasuring) {
      final l10n = AppLocalizations.of(context);
      final sure = await DialogBuilder(
        title: l10n.leaveTrialTitle,
        message: l10n.leaveTrialMessage,
      ).confirm(context, confirmLabel: l10n.leave);
      if (!sure || !mounted) return;
    }
    move();
  }

  Future<void> _exit() async {
    final l10n = AppLocalizations.of(context);
    final recorder = widget.recorder;
    if (recorder == null || recorder.finished) {
      final sure = await DialogBuilder(
        title: l10n.exitWorkout,
        message: l10n.exitWorkoutMessage,
      ).confirm(context, confirmLabel: l10n.exit);
      if (!sure) return;
    } else {
      final finish =
          await DialogBuilder(
            title: l10n.exitWorkout,
            message: _isMeasuring
                ? l10n.exitTrialMessage
                : l10n.exitSessionMessage,
          ).show<bool>(
            context,
            actions: [
              DialogAction(label: l10n.continueLater, onPressed: () => false),
              DialogAction(
                label: l10n.finishWorkout,
                type: .filled,
                onPressed: () => true,
              ),
            ],
          );
      if (finish == null) return;
      if (finish) await recorder.finish();
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    widget.controller.stateNotifier.removeListener(update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:typography, :radii) = context.tokens;
    final current = widget.controller.current;
    final path = widget.controller.path;
    final duration = current?.duration;
    final color = current?.getColor() ?? Colors.grey;
    final dark5 = color.darken(.05);
    final dark25 = color.darken(.25);
    final dark50 = color.darken(.45);

    // The screen has the color of the part, not of the theme, so the buttons
    // on it do not follow the theme either.
    final tone = Tone(
      solid: dark25,
      onSolid: Colors.white,
      soft: dark5,
      tint: dark5,
      content: dark50,
    );
    // A time trial does not wait for the workout to go on.
    final showPaused = !widget.controller.running && current is! TimeTrialBlock;
    final overlayTone = showPaused
        ? tone.copyWith(soft: dark25, content: color)
        : tone;

    final page = AnimatedContainer(
      duration: 300.ms,
      color: color,
      child: Stack(
        fit: .expand,
        children: [
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 56),
                SizedBox(
                  height: 60,
                  child: Wrap(
                    alignment: .center,
                    runAlignment: .center,
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final round in path)
                        _RoundChip(
                          round: round,
                          innermost: round == path.last,
                          color: dark5,
                          textColor: round == path.last ? dark50 : dark25,
                        ),
                    ],
                  ),
                ),
                if (current is TimeTrialBlock)
                  Expanded(child: _buildTrial(tone))
                else ...[
                  Expanded(
                    child: Center(
                      child: SizedBox.square(
                        dimension: 240,
                        child: Stack(
                          fit: .expand,
                          alignment: .center,
                          children: [
                            ListenableBuilder(
                              listenable: widget.controller.tickNotifier,
                              builder: (context, child) {
                                return CircularProgressIndicator(
                                  value: widget.controller.progress,
                                  color: dark25,
                                  backgroundColor: dark5,
                                  strokeCap: .round,
                                  strokeWidth: 4,
                                  trackGap: 4,
                                );
                              },
                            ),
                            Padding(
                              padding: const .only(top: 8),
                              child: Column(
                                mainAxisAlignment: .center,
                                children: [
                                  ListenableBuilder(
                                    listenable: widget.controller.tickNotifier,
                                    builder: (context, child) {
                                      if (current is RepetitionBlock) {
                                        final rep =
                                            widget.controller.currentRep;
                                        return Text(
                                          rep == null
                                              ? '${current.reps}x'
                                              : '$rep/${current.reps}',
                                          style: typography.md
                                              .fs(rep == null ? 72 : 56)
                                              .extraBold
                                              .tabularFigures
                                              .c(dark50),
                                        );
                                      }
                                      return Text(
                                        duration != null
                                            ? (duration -
                                                      widget
                                                          .controller
                                                          .currentElapsed)
                                                  .format(.ms)
                                            : widget.controller.currentElapsed
                                                  .format(
                                                    .ms,
                                                  ),
                                        style: typography.md
                                            .fs(56)
                                            .extraBold
                                            .tabularFigures
                                            .c(
                                              duration == null ? dark5 : dark50,
                                            ),
                                      );
                                    },
                                  ),
                                  Material(
                                    shape: radii.md.shape(),
                                    color: dark5,
                                    child: Padding(
                                      padding: const .symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        switch (current) {
                                          RepetitionBlock(:final tempo?) =>
                                            l10n.tempoValue(tempo.inSeconds),
                                          _ =>
                                            duration?.formatSecondsOrMs() ??
                                                l10n.indeterminate,
                                        },
                                        style: typography.md.extraBold.c(
                                          dark50,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (duration == null || current is RepetitionBlock)
                              Align(
                                alignment: .bottomCenter,
                                child: Button.surface(
                                  label: switch (current) {
                                    Finish _ => l10n.exit,
                                    RepetitionBlock _ => l10n.done,
                                    _ => l10n.next,
                                  },
                                  onPressed: current is Finish
                                      ? () {
                                          Navigator.of(context).pop();
                                        }
                                      : widget.controller.next,
                                  backgroundColor: Colors.white,
                                  tone: tone,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Text(
                    current?.label(l10n).toUpperCase() ?? '',
                    textAlign: .center,
                    maxLines: 2,
                    overflow: .ellipsis,
                    style: typography.md.fs(36).extraBold.c(dark50),
                  ).padded(const .symmetric(horizontal: 16)),
                  if (current is RepetitionBlock && current.note.isNotEmpty)
                    Text(
                      current.note,
                      textAlign: .center,
                      maxLines: 3,
                      overflow: .ellipsis,
                      style: typography.xl.semiBold.c(dark50),
                    ).padded(const .symmetric(horizontal: 16)),
                ],
                const SizedBox(height: 96),
              ],
            ),
          ),
          IgnorePointer(
            child: AnimatedOpacity(
              duration: 200.ms,
              opacity: showPaused ? .8 : 0,
              child: Container(
                padding: const .only(bottom: 96),
                color: dark50,
                alignment: .topCenter,
                child: SafeArea(
                  child: Padding(
                    padding: const .only(top: 100),
                    child: Text(
                      l10n.paused.toUpperCase(),
                      style: typography.md.black.fs(48).c(color),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: .topCenter,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const .all(8),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Button.icon(
                      icon: Icons.menu,
                      tooltip: l10n.workoutParts,
                      tone: overlayTone,
                      type: .tonal,
                      onPressed: _isMeasuring
                          ? null
                          : () => Scaffold.of(context).openDrawer(),
                    ),
                    if (widget.recorder case final recorder?)
                      Button.icon(
                        icon: Icons.edit_note,
                        type: .tonal,
                        tooltip: l10n.sessionDetails,
                        tone: overlayTone,
                        onPressed: () => _openDetails(recorder),
                      ),
                    Button.icon(
                      icon: Icons.close,
                      type: .tonal,
                      tooltip: l10n.exitWorkout,
                      tone: overlayTone,
                      onPressed: _exit,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: .bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const .all(8),
                child: Container(
                  height: 80,
                  decoration: ShapeDecoration(
                    color: dark5,
                    shape: radii.md.shape(),
                  ),
                  child: Row(
                    spacing: 8,
                    mainAxisAlignment: .center,
                    children: [
                      Button.icon(
                        type: .surface,
                        backgroundColor: Colors.white,
                        onPressed: () => _leaveStep(widget.controller.previous),
                        icon: Icons.skip_previous,
                        tooltip: l10n.previous,
                        tone: tone,
                      ),
                      if (widget.controller.running)
                        Button.icon(
                          type: .surface,
                          size: .xl,
                          backgroundColor: Colors.white,
                          onPressed: current is TimeTrialBlock
                              ? null
                              : widget.controller.pause,
                          icon: Icons.pause,
                          tooltip: l10n.pause,
                          tone: tone,
                        )
                      else
                        Button.icon(
                          type: .surface,
                          size: .xl,
                          backgroundColor: Colors.white,
                          onPressed: widget.controller.play,
                          icon: Icons.play_arrow,
                          tooltip: l10n.play,
                          tone: tone,
                        ),
                      Button.icon(
                        type: .surface,
                        backgroundColor: Colors.white,
                        onPressed: () => _leaveStep(widget.controller.next),
                        icon: Icons.skip_next,
                        tooltip: l10n.next,
                        tone: tone,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !_isMeasuring,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exit();
      },
      child: page,
    );
  }

  Widget _buildTrial(Tone tone) {
    final trial = widget.trial;
    if (trial == null) return const SizedBox();
    return TrialView(
      trial: trial,
      names: widget.names,
      tone: tone,
      onStart: () {
        trial.start();
        // For the next step not to wait.
        widget.controller.play();
      },
      onNext: widget.controller.next,
    );
  }
}

class _RoundChip extends StatelessWidget {
  const _RoundChip({
    required this.round,
    required this.innermost,
    required this.color,
    required this.textColor,
  });

  final WorkoutRound round;
  final bool innermost;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final DesignTokens(:typography, :radii) = context.tokens;
    return Container(
      padding: const .symmetric(horizontal: 8, vertical: 2),
      decoration: ShapeDecoration(
        shape: radii.sm.shape(side: BorderSide(color: color)),
        color: innermost ? color : null,
      ),
      child: Text(
        '${round.index + 1}/${round.group.repeat}',
        style: typography.sm.semiBold.c(textColor),
      ),
    );
  }
}

class WorkoutList extends StatelessWidget {
  const WorkoutList({
    required this.controller,
    super.key,
  });

  final WorkoutController controller;

  @override
  Widget build(BuildContext context) {
    final typography = context.tokens.typography;
    return ListenableBuilder(
      listenable: controller.stateNotifier,
      builder: (context, child) {
        final background =
            controller.current?.getColor().withLightness(.3) ??
            Colors.grey.shade900;
        return Drawer(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(right: Radius.circular(16)),
          ),
          backgroundColor: background,
          child: SafeArea(
            right: false,
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    spacing: 8,
                    children: [
                      AspectRatio(
                        aspectRatio: .5,
                        child: Stack(
                          fit: .expand,
                          children: [
                            CustomPaint(
                              painter: TreeLinePainter(type: .groupNode),
                            ),
                            const Center(
                              child: CircleBox(
                                size: 8,
                                border: BorderSide(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          controller.workout.name,
                          style: typography.xl.bold.c(Colors.grey.shade300),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Material(
                    type: .transparency,
                    child: ListView(
                      children: buildPartRows(
                        controller.workout.parts,
                        controller,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
