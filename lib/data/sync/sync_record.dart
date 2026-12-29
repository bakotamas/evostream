/// A row as it travels: whatever it refers to is given by uuid.
class SyncRecord {
  const SyncRecord({
    required this.type,
    required this.uuid,
    required this.rev,
    required this.data,
  });

  factory SyncRecord.fromJson(Map<String, dynamic> json) {
    return SyncRecord(
      type: json['type'] as String,
      uuid: json['uuid'] as String,
      rev: json['rev'] as int?,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  /// The table it is in.
  final String type;
  final String uuid;

  /// The revision of the server it is, or is based on. Null before the first
  /// upload.
  final int? rev;

  /// Null when it is deleted.
  final Map<String, dynamic>? data;

  Map<String, dynamic> toJson() => {
    'type': type,
    'uuid': uuid,
    'rev': rev,
    'deleted': data == null,
    'data': data,
  };
}

/// A record that waits for upload.
class PendingRecord {
  const PendingRecord({
    required this.id,
    required this.version,
    required this.record,
  });

  final int id;

  /// Tells if the row was changed since.
  final int version;
  final SyncRecord record;
}
