import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/trial/trial_result.dart';
import 'package:evostream/utils/duration_extension.dart';

extension TrialDistanceLabel on TrialDistance {
  String get label => meters == null ? name : '$name ($meters m)';
}

extension TrialEntryLabel on TrialEntry {
  /// Everyone in the boat, by the [names] of the athletes.
  String label(Map<int, String> names) =>
      athleteIds.map((id) => names[id]).join(' + ');
}

extension TrialRunLabel on TrialRun {
  /// The time of [entry], or why it has none.
  String resultOf(TrialEntry entry, AppLocalizations l10n) =>
      _resultLabel(timeOf(entry), entry.status, l10n);
}

extension TrialResultLabel on TrialResult {
  /// The time, or why there is none.
  String label(AppLocalizations l10n) => _resultLabel(time, status, l10n);

  String get crewLabel => crew.map((person) => person.name).join(' + ');
}

String _resultLabel(
  Duration? time,
  TrialEntryStatus status,
  AppLocalizations l10n,
) {
  return switch (status) {
    .ok => time?.toStopwatchString() ?? l10n.noTime,
    .didNotStart => l10n.didNotStart,
    .didNotFinish => l10n.didNotFinish,
  };
}
