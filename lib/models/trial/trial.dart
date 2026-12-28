import 'package:collection/collection.dart';
import 'package:evostream/models/trial/trial_distance.dart';

enum TrialStartMode {
  /// Everyone at once.
  mass,

  /// One after the other, with a gap before each.
  handicap,
}

/// Only an entry that is [ok] gets a place.
enum TrialEntryStatus { ok, didNotStart, didNotFinish }

/// An athlete, or a boat with several, in a run. Changes as the run goes.
class TrialEntry {
  /// Null until it is saved.
  int? id;
  List<int> athleteIds;

  /// The time after the start of the entry before it. Null is the default
  /// interval of the run.
  Duration? gap;

  /// When it arrived, or was given up, since the start of the run.
  Duration? finish;
  TrialEntryStatus status;

  TrialEntry({
    required this.athleteIds,
    this.id,
    this.gap,
    this.finish,
    this.status = TrialEntryStatus.ok,
  });

  /// Whether there is nothing to wait for any more.
  bool get isDone => finish != null || status != .ok;
}

/// One start of a time trial block.
class TrialRun {
  /// Null until it is saved.
  int? id;

  /// The block it is a run of, and which run of that, from 0.
  final int partId;
  final int round;

  /// A copy, so that later changes to the distance leave the run as it was.
  TrialDistance? distance;
  TrialStartMode startMode;
  Duration defaultInterval;

  /// Null until it is started.
  DateTime? startedAt;

  /// In the order of their start.
  final List<TrialEntry> entries;

  TrialRun({
    required this.partId,
    required this.round,
    required this.startMode,
    required this.defaultInterval,
    required this.entries,
    this.id,
    this.distance,
    this.startedAt,
  });

  bool get isOver => entries.every((entry) => entry.isDone);

  /// When each of the [entries] starts, since the start of the run.
  List<Duration> get offsets {
    var offset = Duration.zero;
    return [
      for (final (index, entry) in entries.indexed)
        if (index == 0 || startMode == .mass)
          offset
        else
          offset += entry.gap ?? defaultInterval,
    ];
  }

  Duration offsetOf(TrialEntry entry) => offsets[entries.indexOf(entry)];

  /// The time of [entry] from its own start, null while it has none.
  Duration? timeOf(TrialEntry entry) => switch (entry.finish) {
    final finish? when entry.status == .ok => finish - offsetOf(entry),
    _ => null,
  };

  /// Those with a time in the order of their arrival, then the rest in the
  /// order of their start.
  List<TrialEntry> get ranking => [
    ...entries
        .where((entry) => timeOf(entry) != null)
        .sortedBy((entry) => entry.finish!),
    ...entries.where((entry) => timeOf(entry) == null),
  ];

  /// Makes the entries hold just [athleteIds]. Those who were in already keep
  /// their place, the new ones start last.
  void setAthletes(List<int> athleteIds) {
    for (final entry in entries) {
      entry.athleteIds = [...entry.athleteIds.where(athleteIds.contains)];
    }
    entries.removeWhere((entry) => entry.athleteIds.isEmpty);
    final placed = {for (final entry in entries) ...entry.athleteIds};
    entries.addAll([
      for (final id in athleteIds)
        if (!placed.contains(id)) TrialEntry(athleteIds: [id]),
    ]);
  }
}
