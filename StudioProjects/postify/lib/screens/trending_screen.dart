import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_post_provider.dart'; // import your provider
import '../models/post.dart';
import '../widgets/post_widget.dart';

class TrendingScreen extends ConsumerStatefulWidget {
  const TrendingScreen({super.key});

  @override
  ConsumerState<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends ConsumerState<TrendingScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Load initial posts after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homePostProvider.notifier).fetchTrendingPosts(refresh: true);
    });

    _scrollController.addListener(() {
      final state = ref.read(homePostProvider);
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !state.loading &&
          state.hasMore) {
        ref.read(homePostProvider.notifier).fetchTrendingPosts();
      }
    });
  }

  Future<void> _refreshPosts() async {
    await ref.read(homePostProvider.notifier).fetchTrendingPosts(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(homePostProvider);

    return Scaffold(
      // You can add AppBar here if needed
      body: RefreshIndicator(
        onRefresh: _refreshPosts,
        child: ListView.builder(
          controller: _scrollController,
          itemCount: postState.posts.length + (postState.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == postState.posts.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final post = postState.posts[index];
            return PostWidget(
              post: post,
              onLikeToggle: () =>
                  ref.read(homePostProvider.notifier).toggleLike(post),
              onAddComment: (comment) =>
                  ref.read(homePostProvider.notifier).addComment(post.id, comment),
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
