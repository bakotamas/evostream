import 'package:collection/collection.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/server/sync_indicator.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/models/trial/trial_result.dart';
import 'package:evostream/utils/duration_extension.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// The times of the athlete who uses the app: those on the same distance, in
/// the same boat, together.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.data;
    return AppPage.fixed(
      title: l10n.progress,
      actions: const [SyncIndicator()],
      body: AsyncView.stream(
        stream: () => data.trials
            .watchResultsOf(data.sync!.user.profileId)
            .map((results) => [...results.where((r) => r.time != null)]),
        emptyBuilder: (context) => EmptyState(
          title: l10n.noResults,
          description: l10n.noResultsHint,
        ),
        builder: _buildGroups,
      ),
    );
  }

  Widget _buildGroups(BuildContext context, List<TrialResult> results) {
    // The one with the latest result is the first.
    final groups = groupBy(
      results,
      (result) => (
        result.distance?.id,
        result.crew.map((person) => person.id).join(','),
      ),
    );
    return ListView(
      children: [
        for (final (index, MapEntry(:key, value: results))
            in groups.entries.indexed)
          CollapsibleSection(
            key: ValueKey(key),
            title:
                results.first.distance?.label ??
                AppLocalizations.of(context).withoutDistance,
            subtitle: results.first.crewLabel,
            initiallyExpanded: index == 0,
            padding: const .fromLTRB(16, 8, 16, 16),
            child: _Group(results),
          ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.results);

  /// The latest first.
  final List<TrialResult> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final best = results.reduce((a, b) => b.time! < a.time! ? b : a);
    final day = DateFormat.Md(l10n.localeName);
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        StatTile(
          label: l10n.bestTime,
          value: best.time!.toStopwatchString(),
          caption: best.startedAt.formatDate(context),
          icon: Icons.emoji_events,
        ),
        if (results.length > 1)
          BarChart(
            semanticLabel: l10n.progress,
            entries: [
              for (final result in results.reversed)
                BarChartEntry(
                  label: day.format(result.startedAt),
                  value: result.time!.inMilliseconds / _minute,
                ),
            ],
            format: (minutes) => Duration(
              milliseconds: (minutes * _minute).round(),
            ).toStopwatchString(decimals: 0),
          ),
        Column(
          children: [
            for (final result in results)
              Tile(
                title: result.time!.toStopwatchString(),
                subtitle: result.startedAt.formatDateTime(context),
                dense: true,
              ),
          ],
        ),
      ],
    );
  }

  /// The chart goes by minutes, for its axis to end at a round time.
  static const _minute = Duration.millisecondsPerMinute;
}
