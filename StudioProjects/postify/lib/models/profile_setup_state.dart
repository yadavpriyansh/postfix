import 'dart:io';

class ProfileSetupState {
  final File? imageFile;
  final String? username;
  final String? bio;
  final String? profilePicUrl;
  final bool loading;
  final String? error;

  ProfileSetupState({
    this.imageFile,
    this.username,
    this.bio,
    this.profilePicUrl,
    this.loading = false,
    this.error,
  });

  ProfileSetupState copyWith({
    File? imageFile,
    String? username,
    String? bio,
    String? profilePicUrl,
    bool? loading,
    String? error,
  }) {
    return ProfileSetupState(
      imageFile: imageFile ?? this.imageFile,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}
