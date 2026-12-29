/// An account on the server of the team.
class ServerUser {
  const ServerUser({
    required this.id,
    required this.username,
    required this.isCoach,
    required this.profileId,
    required this.name,
  });

  factory ServerUser.fromJson(Map<String, dynamic> json) {
    return ServerUser(
      id: json['id'] as int,
      username: json['username'] as String,
      isCoach: json['role'] == 'coach',
      profileId: json['profileId'] as String,
      name: json['name'] as String,
    );
  }

  final int id;
  final String username;
  final bool isCoach;

  /// The uuid of the coach or the athlete whose account it is.
  final String profileId;
  final String name;

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'role': isCoach ? 'coach' : 'athlete',
    'profileId': profileId,
    'name': name,
  };
}
