enum UserRole { adotante, protetor }

UserRole userRoleFromString(String? value) {
  return value == 'protetor' ? UserRole.protetor : UserRole.adotante;
}

String userRoleToString(UserRole role) {
  return role == UserRole.protetor ? 'protetor' : 'adotante';
}

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final UserRole role;
  final List<String> favoriteAnimalIds;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.favoriteAnimalIds = const [],
  });

  bool isFavorite(String animalId) => favoriteAnimalIds.contains(animalId);

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      role: userRoleFromString(map['role'] as String?),
      favoriteAnimalIds: List<String>.from(map['favoriteAnimalIds'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'role': userRoleToString(role),
      'favoriteAnimalIds': favoriteAnimalIds,
    };
  }

  AppUser copyWith({
    String? displayName,
    UserRole? role,
    List<String>? favoriteAnimalIds,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      favoriteAnimalIds: favoriteAnimalIds ?? this.favoriteAnimalIds,
    );
  }
}
