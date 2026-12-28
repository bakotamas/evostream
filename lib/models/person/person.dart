/// An athlete or a coach of the team.
class Person {
  final int id;
  final String name;

  /// No longer picked for new sessions, but kept for the old ones.
  final bool archived;

  const Person({
    required this.id,
    required this.name,
    this.archived = false,
  });
}
