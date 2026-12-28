import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/workout/workout.dart';

extension WorkoutPartLabel on WorkoutPart {
  String label(AppLocalizations l10n) => switch (this) {
    Work _ => l10n.work,
    Rest _ => l10n.rest,
    Prepare _ => l10n.prepare,
    Finish _ => l10n.finish,
    RepetitionBlock(:final name) => name.isEmpty ? l10n.repetitions : name,
    TimeTrialBlock _ => l10n.timeTrial,
    WorkoutPartGroup _ => l10n.group,
  };
}
