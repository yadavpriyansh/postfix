import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return null;

  final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  if (!doc.exists) return null;

  return {
    'profilePicUrl': doc.data()?['profilePicUrl'] as String? ?? '',
    'username': doc.data()?['username'] as String? ?? 'No username',
    'bio': doc.data()?['bio'] as String? ?? '',
    'email': FirebaseAuth.instance.currentUser?.email ?? '',
  };
});
