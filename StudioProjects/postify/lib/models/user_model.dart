class AppUser {
  final String email;
  final String username;
  final String bio;
  final String? photoUrl;
  final DateTime? createdAt;

  AppUser({
    required this.email,
    required this.username,
    required this.bio,
    this.photoUrl,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "email": email,
      "username": username,
      "bio": bio,
      "photoUrl": photoUrl,
      "createdAt": createdAt?.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      email: map["email"],
      username: map["username"],
      bio: map["bio"],
      photoUrl: map["photoUrl"],
      createdAt: map["createdAt"] != null
          ? DateTime.parse(map["createdAt"])
          : null,
    );
  }
}
