import 'package:collection/collection.dart';

const _equality = DeepCollectionEquality();

bool sameData(Object? a, Object? b) => _equality.equals(a, b);

/// Merges two versions of a record, of a time trial or of an entry in it, that
/// were both made of [base]. Null is one that is deleted, or not there yet.
///
/// What only one side changed stays changed. Where both did, [mine] wins, and
/// any change wins over a deletion.
Map<String, dynamic>? mergeRecords({
  required Map<String, dynamic>? base,
  required Map<String, dynamic>? mine,
  required Map<String, dynamic>? theirs,
}) {
  if (mine == null) {
    return base != null && sameData(theirs, base) ? null : theirs;
  }
  if (theirs == null) {
    return base != null && sameData(mine, base) ? null : mine;
  }
  return {
    for (final key in {...theirs.keys, ...mine.keys})
      key: _mergeField(key, base?[key], mine[key], theirs[key]),
  };
}

Object? _mergeField(String key, Object? base, Object? mine, Object? theirs) {
  if (sameData(mine, base)) return theirs;
  if (sameData(theirs, base)) return mine;
  return switch (key) {
    'athleteIds' || 'coachIds' => _mergeSets(
      base as List? ?? const [],
      mine! as List,
      theirs! as List,
    ),
    'runs' => _mergeItems(
      base as List? ?? const [],
      mine! as List,
      theirs! as List,
    ),
    'entries' => _mergeItems(
      base as List? ?? const [],
      mine! as List,
      theirs! as List,
    ).sortedBy((entry) => entry['position'] as int),
    _ => mine,
  };
}

/// Keeps what both have, and what either of them added.
List<dynamic> _mergeSets(List base, List mine, List theirs) {
  return [
    for (final id in {...mine, ...theirs}.cast<String>().sorted())
      if (!base.contains(id) || (mine.contains(id) && theirs.contains(id))) id,
  ];
}

List<Map<String, dynamic>> _mergeItems(List base, List mine, List theirs) {
  Map<String, Map<String, dynamic>> byUuid(List items) => {
    for (final item in items.cast<Map<String, dynamic>>())
      item['uuid'] as String: item,
  };
  final baseItems = byUuid(base);
  final myItems = byUuid(mine);
  final theirItems = byUuid(theirs);
  return [
    for (final uuid in {...theirItems.keys, ...myItems.keys})
      ?mergeRecords(
        base: baseItems[uuid],
        mine: myItems[uuid],
        theirs: theirItems[uuid],
      ),
  ];
}
