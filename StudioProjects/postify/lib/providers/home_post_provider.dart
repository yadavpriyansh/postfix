import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post.dart';

final homePostProvider = StateNotifierProvider<HomePostNotifier, HomePostState>((ref) {
  return HomePostNotifier();
});

class HomePostState {
  final bool loading;
  final String? error;
  final List<Post> posts;
  final bool hasMore;
  final DocumentSnapshot? lastDocument;

  HomePostState({
    this.loading = false,
    this.error,
    this.posts = const [],
    this.hasMore = true,
    this.lastDocument,
  });

  HomePostState copyWith({
    bool? loading,
    String? error,
    List<Post>? posts,
    bool? hasMore,
    DocumentSnapshot? lastDocument,
  }) {
    return HomePostState(
      loading: loading ?? this.loading,
      error: error,
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      lastDocument: lastDocument ?? this.lastDocument,
    );
  }
}

class HomePostNotifier extends StateNotifier<HomePostState> {
  static const int _limit = 10;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _postsCollection = 'posts';

  HomePostNotifier() : super(HomePostState());

  Future<void> fetchPosts({bool refresh = false}) async {
    if (state.loading) return;
    if (!refresh && !state.hasMore) return;

    try {
      state = state.copyWith(loading: true, error: null);

      Query query = _firestore
          .collection(_postsCollection)
          .orderBy('createdAt', descending: true)
          .limit(_limit);

      if (!refresh && state.lastDocument != null) {
        query = query.startAfterDocument(state.lastDocument!);
      }

      final snapshot = await query.get();

      final fetchedPosts = snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();

      final hasMore = fetchedPosts.length == _limit;
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      final posts = refresh ? fetchedPosts : [...state.posts, ...fetchedPosts];

      state = state.copyWith(
        loading: false,
        posts: posts,
        hasMore: hasMore,
        lastDocument: lastDoc,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> fetchTrendingPosts({bool refresh = false}) async {
    if (state.loading) return;
    if (!refresh && !state.hasMore) return;

    try {
      state = state.copyWith(loading: true, error: null);

      Query query = _firestore
          .collection(_postsCollection)
          .orderBy('likesCount', descending: true)
          .limit(_limit);

      if (!refresh && state.lastDocument != null) {
        query = query.startAfterDocument(state.lastDocument!);
      }

      final snapshot = await query.get();

      final fetchedPosts = snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();

      final hasMore = fetchedPosts.length == _limit;
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      final posts = refresh ? fetchedPosts : [...state.posts, ...fetchedPosts];

      state = state.copyWith(
        loading: false,
        posts: posts,
        hasMore: hasMore,
        lastDocument: lastDoc,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  Future<void> fetchUserPosts({bool refresh = false}) async {
    if (state.loading) return;
    if (!refresh && !state.hasMore) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        state = state.copyWith(error: 'User not logged in');
        return;
      }

      state = state.copyWith(loading: true, error: null);

      Query query = _firestore
          .collection(_postsCollection)
          .where('userId', isEqualTo: user.uid) // only current user posts
          .orderBy('createdAt', descending: true)
          .limit(_limit);

      if (!refresh && state.lastDocument != null) {
        query = query.startAfterDocument(state.lastDocument!);
      }

      final snapshot = await query.get();

      final fetchedPosts = snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();

      final hasMore = fetchedPosts.length == _limit;
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      final posts = refresh ? fetchedPosts : [...state.posts, ...fetchedPosts];

      state = state.copyWith(
        loading: false,
        posts: posts,
        hasMore: hasMore,
        lastDocument: lastDoc,
      );
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }


  Future<void> toggleLike(Post post) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final postRef = _firestore.collection(_postsCollection).doc(post.id);

    final liked = post.likedBy.contains(userId);

    try {
      if (liked) {
        await postRef.update({
          'likedBy': FieldValue.arrayRemove([userId]),
          'likesCount': FieldValue.increment(-1),
        });
      } else {
        await postRef.update({
          'likedBy': FieldValue.arrayUnion([userId]),
          'likesCount': FieldValue.increment(1),
        });
      }

      // Update local state instantly
      final updatedPosts = state.posts.map((p) {
        if (p.id == post.id) {
          final likedBy = liked
              ? (List<String>.from(p.likedBy)..remove(userId))
              : (List<String>.from(p.likedBy)..add(userId));
          final likesCount = liked ? p.likesCount - 1 : p.likesCount + 1;

          return Post(
            id: p.id,
            userId: p.userId,
            username: p.username,
            email: p.email,
            imageUrl: p.imageUrl,
            caption: p.caption,
            description: p.description,
            likesCount: likesCount,
            likedBy: likedBy,
            comments: p.comments,
            createdAt: p.createdAt,
          );
        }
        return p;
      }).toList();

      state = state.copyWith(posts: updatedPosts);
    } catch (e) {
      // Optionally handle error
    }
  }


  Future<void> addComment(String postId, String commentText) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final data = userDoc.data() ?? {};

    final username = data['username'] as String? ?? user.displayName ?? 'Unknown';
    final profilePicUrl = data['profilePicUrl'] as String? ?? '';

    final comment = Comment(
      userId: user.uid,
      username: username,  // Use Firestore username here
      comment: commentText,
      createdAt: Timestamp.now(),
      profilePicUrl: profilePicUrl,
    );

    final postRef = _firestore.collection(_postsCollection).doc(postId);

    try {
      await postRef.update({
        'comments': FieldValue.arrayUnion([comment.toMap()]),
      });

      final updatedPosts = state.posts.map((post) {
        if (post.id == postId) {
          final newComments = List<Comment>.from(post.comments)..add(comment);
          return Post(
            id: post.id,
            userId: post.userId,
            username: post.username,
            email: post.email,
            imageUrl: post.imageUrl,
            caption: post.caption,
            description: post.description,
            likesCount: post.likesCount,
            likedBy: post.likedBy,
            comments: newComments,
            createdAt: post.createdAt,
          );
        }
        return post;
      }).toList();

      state = state.copyWith(posts: updatedPosts);
    } catch (e) {
      // handle error if needed
    }
  }
}
