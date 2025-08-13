import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_model.dart';

class UserRepository {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  Future<String?> uploadProfileImage(String email, File file) async {
    try {
      final ref = _storage.ref().child("profile_pics/$email.jpg");
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveUser(AppUser user) async {
    await _firestore.collection("users").doc(user.email).set(user.toMap());
  }

  Future<AppUser?> getUser(String email) async {
    final doc = await _firestore.collection("users").doc(email).get();
    if (doc.exists) {
      return AppUser.fromMap(doc.data()!);
    }
    return null;
  }
}
