
import 'dart:io';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';

// Main provider for managing post actions (create, delete)
final postProvider = StateNotifierProvider<PostNotifier, PostState>((ref) {
  return PostNotifier();
});

// Stream provider to fetch ONLY the current user's posts
final userPostsProvider = StreamProvider.autoDispose<List<Post>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('posts')
      .where('userId', isEqualTo: user.uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) =>
      snapshot.docs.map((doc) => Post.fromDocument(doc)).toList());
});

class PostState {
  final bool loading;
  final String? error;

  PostState({this.loading = false, this.error});

  PostState copyWith({bool? loading, String? error}) {
    return PostState(
      loading: loading ?? this.loading,
      error: error,
    );
  }
}

class PostNotifier extends StateNotifier<PostState> {
  PostNotifier() : super(PostState());


  Future<String?> _uploadImageToCloudinary(File image) async {
    const cloudName = 'duk73pndi';
    const uploadPreset = 'imagePreset';

    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', image.path));

      print("📤 Uploading image to Cloudinary: ${image.path}");

      final response = await request.send();

      print("🔍 Cloudinary status: ${response.statusCode}");

      final respStr = await response.stream.bytesToString();
      print("📦 Cloudinary raw response: $respStr");

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(respStr);
        print("✅ Image uploaded successfully. URL: ${jsonResp['secure_url']}");
        return jsonResp['secure_url'] as String?;
      } else {
        state = state.copyWith(error: 'Failed to upload image to Cloudinary');
        return null;
      }
    } catch (e, stack) {
      print("🔥 Upload to Cloudinary failed: $e");
      print(stack);
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<bool> createPost({
    required File imageFile,
    required String caption,
    String description = '',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      state = state.copyWith(error: 'User not logged in');
      return false;
    }

    state = state.copyWith(loading: true, error: null);

    try {
      final imageUrl = await _uploadImageToCloudinary(imageFile);
      if (imageUrl == null) {
        print("❌ Post creation failed: Image upload returned null");
        state = state.copyWith(loading: false);
        return false;
      }

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final username = userDoc.data()?['username'] ?? 'Unknown';
      final email = userDoc.data()?['email'] ?? user.email ?? '';

      final postDoc = FirebaseFirestore.instance.collection('posts').doc();

      final newPost = Post(
        id: postDoc.id,
        userId: user.uid,
        username: username,
        email: email,
        imageUrl: imageUrl,
        caption: caption,
        description: description,
        likesCount: 0,
        likedBy: [],
        comments: [],
        createdAt: Timestamp.now(),
      );

      await postDoc.set(newPost.toMap());

      print("✅ Post created successfully with ID: ${postDoc.id}");

      state = state.copyWith(loading: false);
      return true;
    } catch (e, stack) {
      print("🔥 Error creating post: $e");
      print(stack);
      state = state.copyWith(error: e.toString(), loading: false);
      return false;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await FirebaseFirestore.instance
          .collection('posts')
          .doc(postId)
          .delete();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
