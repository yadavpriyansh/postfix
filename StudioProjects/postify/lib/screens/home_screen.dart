import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_post_provider.dart';
import '../widgets/post_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Load initial posts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homePostProvider.notifier).fetchPosts(refresh: true);
    });

    // Infinite scroll listener
    _scrollController.addListener(() {
      final state = ref.read(homePostProvider);
      final triggerFetchDistance = 200;

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - triggerFetchDistance &&
          !state.loading &&
          state.hasMore) {
        ref.read(homePostProvider.notifier).fetchPosts();
      }
    });
  }

  Future<void> _refreshPosts() async {
    await ref.read(homePostProvider.notifier).fetchPosts(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(homePostProvider);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        onRefresh: _refreshPosts,
        child: ListView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: postState.posts.length + (postState.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == postState.posts.length) {
              // Loading indicator for pagination
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final post = postState.posts[index];
            return PostWidget(
              post: post,
              onLikeToggle: () => ref
                  .read(homePostProvider.notifier)
                  .toggleLike(post),
              onAddComment: (comment) => ref
                  .read(homePostProvider.notifier)
                  .addComment(post.id, comment),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}




// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/home_post_provider.dart'; // import your new provider
// import '../models/post.dart';
// import '../widgets/post_widget.dart';
//
// class HomeScreen extends ConsumerStatefulWidget {
//   const HomeScreen({super.key});
//
//   @override
//   ConsumerState<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends ConsumerState<HomeScreen> {
//   final ScrollController _scrollController = ScrollController();
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Load initial posts after first frame
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.read(homePostProvider.notifier).fetchPosts(refresh: true);
//     });
//
//     _scrollController.addListener(() {
//       final state = ref.read(homePostProvider);
//       if (_scrollController.position.pixels >=
//           _scrollController.position.maxScrollExtent - 200 &&
//           !state.loading &&
//           state.hasMore) {
//         ref.read(homePostProvider.notifier).fetchPosts();
//       }
//     });
//
//     _refreshPosts();
//   }
//
//   Future<void> _refreshPosts() async {
//     await ref.read(homePostProvider.notifier).fetchPosts(refresh: true);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final postState = ref.watch(homePostProvider);
//
//     return Scaffold(
//       // appBar: AppBar(title: const Text('Home')),
//       body: RefreshIndicator(
//         onRefresh: _refreshPosts,
//         child: ListView.builder(
//           controller: _scrollController,
//           itemCount: postState.posts.length + (postState.hasMore ? 1 : 0),
//           itemBuilder: (context, index) {
//             if (index == postState.posts.length) {
//               // Show loading spinner at bottom when fetching more posts
//               return const Padding(
//                 padding: EdgeInsets.symmetric(vertical: 16),
//                 child: Center(child: CircularProgressIndicator()),
//               );
//             }
//
//             final post = postState.posts[index];
//             return PostWidget(
//               post: post,
//               onLikeToggle: () =>
//                   ref.read(homePostProvider.notifier).toggleLike(post),
//               onAddComment: (comment) =>
//                   ref.read(homePostProvider.notifier).addComment(post.id, comment),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _scrollController.dispose();
//     super.dispose();
//   }
// }