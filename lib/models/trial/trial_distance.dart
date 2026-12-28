/// A course the team is timed on: a standard distance, or one particular to a
/// place.
class TrialDistance {
  /// Null until it is saved.
  final int? id;
  final String name;

  /// How to follow it, such as the route and the turns.
  final String description;
  final int? meters;

  /// No longer picked for new trials, but kept for the old ones.
  final bool archived;

  const TrialDistance({
    required this.name,
    this.id,
    this.description = '',
    this.meters,
    this.archived = false,
  });

  /// The copy a run keeps, to go with the [id] stored next to it.
  factory TrialDistance.fromJson(Map<String, dynamic> json, {int? id}) {
    return TrialDistance(
      id: id,
      name: json['name'] as String,
      description: json['description'] as String,
      meters: json['meters'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'meters': meters,
  };
}
