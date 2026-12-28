import 'package:clock/clock.dart';
import 'package:evostream/components/discard_guard.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/weather_label.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_results.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_screen.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// Opens a new session of [plan] to schedule, for the next hour at first.
Future<void> scheduleSession(BuildContext context, Workout plan) {
  final now = clock.now();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => SessionScreen(
        session: WorkoutSession(
          workout: plan,
          plannedAt: DateTime(now.year, now.month, now.day, now.hour + 1),
        ),
      ),
    ),
  );
}

/// The details of a session, to fill in before, during or after it, and the
/// way to its workout.
class SessionScreen extends StatefulWidget {
  const SessionScreen({
    required this.session,
    this.inWorkout = false,
    super.key,
  });

  final WorkoutSession session;

  /// Whether the page is open over the workout of the session.
  final bool inWorkout;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final _form = GlobalKey<FormState>();

  // Set by the fields when the form is saved.
  late DateTime? _plannedAt = widget.session.plannedAt;
  late List<int> _athleteIds;
  late List<int> _coachIds;
  late String _note;
  late WeatherCondition? _condition;
  late int? _tempC;
  late double? _windMs;
  late WindDirection? _windDir;

  bool _changed = false;

  Future<(List<Person>, List<Person>, List<TrialRun>)> _load() {
    final data = context.data;
    final id = widget.session.id;
    return (
      data.athletes.getAll(),
      data.coaches.getAll(),
      id == null ? Future.value(<TrialRun>[]) : data.trials.ofSession(id),
    ).wait;
  }

  /// Gives the id of the saved session, or null when a field is not valid.
  Future<int?> _save() async {
    final form = _form.currentState!;
    if (!form.validate()) return null;
    form.save();

    final weather = Weather(
      condition: _condition,
      tempC: _tempC,
      windMs: _windMs,
      windDir: _windDir,
    );
    return context.data.sessions.save(
      WorkoutSession(
        id: widget.session.id,
        workout: widget.session.workout,
        plannedAt: _plannedAt,
        athleteIds: _athleteIds,
        coachIds: _coachIds,
        note: _note,
        weather: weather.isEmpty ? null : weather,
      ),
    );
  }

  Future<void> _saveAndClose() async {
    if (await _save() != null && mounted) Navigator.of(context).pop();
  }

  Future<void> _saveAndRun() async {
    final data = context.data;
    final id = await _save();
    if (id == null) return;
    if (widget.session.status == .planned) await data.sessions.start(id);
    final route = await sessionWorkoutRoute(data, id);
    if (mounted) await Navigator.of(context).pushReplacement(route);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await DialogBuilder(
      title: l10n.deleteSession,
      message: l10n.deleteSessionMessage,
      tone: context.tokens.colors.error,
    ).confirm(context, confirmLabel: l10n.delete);
    if (!sure || !mounted) return;
    await context.data.sessions.delete(widget.session.id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = widget.session;
    final isSaved = session.id != null;
    // A new session that is not scheduled can only be started.
    final canSave = isSaved || session.plannedAt != null;

    return DiscardGuard(
      hasChanges: _changed,
      child: Scaffold(
        body: AppPage.fixed(
          title: session.workout.name,
          actions: [
            if (isSaved && !widget.inWorkout)
              Button.icon(
                icon: Icons.delete,
                tone: context.tokens.colors.error,
                tooltip: l10n.delete,
                onPressed: _delete,
              ),
          ],
          body: SafeArea(
            top: false,
            child: AsyncView(
              load: _load,
              builder: (context, loaded) => Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const .all(16),
                      child: Form(
                        key: _form,
                        onChanged: () => setState(() => _changed = true),
                        child: _buildFields(
                          athletes: loaded.$1,
                          coaches: loaded.$2,
                          runs: loaded.$3,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: .end,
                    spacing: 8,
                    children: [
                      if (canSave)
                        Button(
                          type: session.status == .finished || widget.inWorkout
                              ? .filled
                              : .tonal,
                          label: l10n.save,
                          selfLoading: true,
                          onPressed: _saveAndClose,
                        ),
                      if (session.status != .finished &&
                          !widget.inWorkout &&
                          (isSaved || !canSave))
                        Button(
                          label: session.status == .running
                              ? l10n.continueWorkout
                              : l10n.start,
                          icon: Icons.play_arrow,
                          selfLoading: true,
                          onPressed: _saveAndRun,
                        ),
                    ],
                  ).padded(const .all(8)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFields({
    required List<Person> athletes,
    required List<Person> coaches,
    required List<TrialRun> runs,
  }) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography) = context.tokens;
    final WorkoutSession(
      :status,
      :plannedAt,
      :startedAt,
      :finishedAt,
      :weather,
    ) = widget.session;
    final startedRuns = runs.where((run) => run.startedAt != null);
    final names = {for (final athlete in athletes) athlete.id: athlete.name};

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        if (startedAt != null)
          Text(
            [
              startedAt.formatDateTime(context),
              if (finishedAt != null) finishedAt.formatDateTime(context),
            ].join(' – '),
            style: typography.md.c(colors.onSurfaceMuted),
          )
        else if (plannedAt != null)
          DateField(
            label: l10n.plannedAt,
            includeTime: true,
            initialValue: plannedAt,
            onSaved: (date) => _plannedAt = date,
          ),
        if (startedRuns.isNotEmpty) ...[
          Text(l10n.results, style: typography.titleSm.c(colors.onSurface)),
          for (final run in startedRuns) TrialResults(run: run, names: names),
        ],
        _PeopleField(
          label: l10n.athletes,
          emptyHelper: l10n.addOnTeamPage,
          people: athletes,
          initialIds: widget.session.athleteIds,
          onSaved: (ids) => _athleteIds = ids!,
        ),
        _PeopleField(
          label: l10n.coaches,
          emptyHelper: l10n.addOnTeamPage,
          people: coaches,
          initialIds: widget.session.coachIds,
          onSaved: (ids) => _coachIds = ids!,
        ),
        TextInputField.multiline(
          label: l10n.note,
          helper: l10n.noteHelper,
          initialValue: widget.session.note,
          onSaved: (note) => _note = note!.trim(),
        ),
        Text(l10n.weather, style: typography.titleSm.c(colors.onSurface)),
        SelectField<WeatherCondition?>(
          label: l10n.weatherCondition,
          choices: [
            Choice(null, l10n.notSet),
            for (final condition in WeatherCondition.values)
              Choice(condition, condition.label(l10n), icon: condition.icon),
          ],
          initialValue: weather?.condition,
          onSaved: (condition) => _condition = condition,
        ),
        NumberField(
          label: l10n.temperature,
          unit: '°C',
          min: -50,
          max: 60,
          initialValue: weather?.tempC,
          onSaved: (temp) => _tempC = temp?.toInt(),
        ),
        NumberField(
          label: l10n.wind,
          unit: 'm/s',
          min: 0,
          max: 60,
          step: .5,
          fractionDigits: 1,
          initialValue: weather?.windMs,
          onSaved: (wind) => _windMs = wind?.toDouble(),
        ),
        SelectField<WindDirection?>(
          label: l10n.windDirection,
          choices: [
            Choice(null, l10n.notSet),
            for (final direction in WindDirection.values)
              Choice(direction, direction.label(l10n)),
          ],
          initialValue: weather?.windDir,
          onSaved: (direction) => _windDir = direction,
        ),
      ],
    );
  }
}

/// Picks from [people], leaving out the archived ones that are not in
/// [initialIds].
class _PeopleField extends StatelessWidget {
  const _PeopleField({
    required this.label,
    required this.emptyHelper,
    required this.people,
    required this.initialIds,
    required this.onSaved,
  });

  final String label;
  final String emptyHelper;
  final List<Person> people;
  final List<int> initialIds;
  final FormFieldSetter<List<int>> onSaved;

  @override
  Widget build(BuildContext context) {
    final choices = [
      for (final person in people)
        if (!person.archived || initialIds.contains(person.id))
          Choice(
            person.id,
            person.name,
            tileContent: TileContent(
              title: person.name,
              leadingBuilder: (context, size) =>
                  Avatar(name: person.name, diameter: size),
            ),
          ),
    ];
    return MultiSelectField<int>(
      label: label,
      helper: choices.isEmpty ? emptyHelper : null,
      enabled: choices.isNotEmpty,
      choices: choices,
      initialValue: initialIds,
      onSaved: onSaved,
    );
  }
}
