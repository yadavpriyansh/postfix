import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/profile_setup_state.dart';


final profileSetupProvider = StateNotifierProvider<ProfileSetupNotifier, ProfileSetupState>((ref) {
  return ProfileSetupNotifier();
});

class ProfileSetupNotifier extends StateNotifier<ProfileSetupState> {
  ProfileSetupNotifier() : super(ProfileSetupState());

  void setImage(File file) {
    state = state.copyWith(imageFile: file);
  }

  void setUsername(String username) {
    state = state.copyWith(username: username);
  }

  void setBio(String bio) {
    state = state.copyWith(bio: bio);
  }

  Future<String?> _uploadImageToCloudinary(File image) async {
    const cloudName = 'duk73pndi';
    const uploadPreset = 'imagePreset';

    final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    final response = await request.send();

    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final jsonResp = jsonDecode(respStr);
      return jsonResp['secure_url'] as String?;
    } else {
      state = state.copyWith(error: 'Failed to upload image to Cloudinary');
      print('Cloudinary upload failed with status: ${response.statusCode}');
      return null;
    }
  }

  Future<bool> saveProfile() async {
    if (state.username == null || state.username!.isEmpty) {
      state = state.copyWith(error: "Username cannot be empty");
      print('Error: Username empty');
      return false;
    }

    if (state.imageFile == null) {
      state = state.copyWith(error: "Please select a profile image");
      print('Error: No image selected');
      return false;
    }

    state = state.copyWith(loading: true, error: null);

    try {
      final imageUrl = await _uploadImageToCloudinary(state.imageFile!);
      if (imageUrl == null) {
        state = state.copyWith(loading: false);
        print('Error: Cloudinary upload returned null URL');
        return false;
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        state = state.copyWith(error: "User not logged in", loading: false);
        print('Error: User not logged in');
        return false;
      }

      final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
      await userDoc.set({
        'email': user.email,
        'username': state.username,
        'bio': state.bio ?? '',
        'profilePicUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      state = state.copyWith(profilePicUrl: imageUrl, loading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), loading: false);
      print('Exception caught in saveProfile: $e');
      return false;
    }
  }
}
