import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String userId;
  final String username;
  final String comment;
  final Timestamp createdAt;
  final String profilePicUrl;  // added

  Comment({
    required this.userId,
    required this.username,
    required this.comment,
    required this.createdAt,
    this.profilePicUrl = '',  // optional with default empty string
  });

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'username': username,
    'comment': comment,
    'createdAt': createdAt,
    'profilePicUrl': profilePicUrl,  // added
  };

  factory Comment.fromMap(Map<String, dynamic> map) {
    return Comment(
      userId: map['userId'],
      username: map['username'],
      comment: map['comment'],
      createdAt: map['createdAt'],
      profilePicUrl: map['profilePicUrl'] ?? '',  // added
    );
  }
}

class Post {
  final String id;
  final String userId;
  final String username;
  final String email;
  final String imageUrl;
  final String caption;
  final String description;
  final int likesCount;
  final List<String> likedBy;
  final List<Comment> comments;
  final Timestamp createdAt;

  Post({
    required this.id,
    required this.userId,
    required this.username,
    required this.email,
    required this.imageUrl,
    required this.caption,
    this.description = '',
    this.likesCount = 0,
    this.likedBy = const [],
    this.comments = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'username': username,
    'email': email,
    'imageUrl': imageUrl,
    'caption': caption,
    'description': description,
    'likesCount': likesCount,
    'likedBy': likedBy,
    'comments': comments.map((c) => c.toMap()).toList(),
    'createdAt': createdAt,
  };

  factory Post.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Post(
      id: doc.id,
      userId: data['userId'],
      username: data['username'],
      email: data['email'],
      imageUrl: data['imageUrl'],
      caption: data['caption'],
      description: data['description'] ?? '',
      likesCount: data['likesCount'] ?? 0,
      likedBy: List<String>.from(data['likedBy'] ?? []),
      comments: (data['comments'] as List<dynamic>? ?? [])
          .map((e) => Comment.fromMap(e))
          .toList(),
      createdAt: data['createdAt'],
    );
  }
}
