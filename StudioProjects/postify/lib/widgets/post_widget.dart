import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post.dart';

class PostWidget extends ConsumerWidget {
  final Post post;
  final VoidCallback? onLikeToggle;
  final Future<void> Function(String comment)? onAddComment;

  const PostWidget({
    required this.post,
    this.onLikeToggle,
    this.onAddComment,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final isLiked = post.likedBy.contains(currentUserId);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Username
            Text(
              post.username,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),

            // Post image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                post.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: progress.expectedTotalBytes != null
                            ? progress.cumulativeBytesLoaded /
                            (progress.expectedTotalBytes ?? 1)
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image, size: 40),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Like button + count
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                    color: isLiked ? Colors.red : Colors.grey,
                  ),
                  onPressed: onLikeToggle,
                ),
                Text(
                  '${post.likesCount} likes',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),

            // Description
            if (post.description.isNotEmpty) ...[
              Text(
                post.description,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
            ],

            // Comments section
            ExpansionTile(
              title: Text(
                'Comments (${post.comments.length})',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              children: [
                for (final comment in post.comments)
                  ListTile(
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: comment.profilePicUrl.isNotEmpty
                          ? NetworkImage(comment.profilePicUrl)
                          : null,
                      child: comment.profilePicUrl.isEmpty
                          ? const Icon(Icons.person, size: 16, color: Colors.grey)
                          : null,
                    ),
                    title: Text(
                      comment.username,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(comment.comment),
                  ),
                _AddCommentField(
                  postId: post.id,
                  onAddComment: onAddComment,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddCommentField extends ConsumerStatefulWidget {
  final String postId;
  final Future<void> Function(String comment)? onAddComment;

  const _AddCommentField({
    required this.postId,
    this.onAddComment,
    super.key,
  });

  @override
  ConsumerState<_AddCommentField> createState() => _AddCommentFieldState();
}

class _AddCommentFieldState extends ConsumerState<_AddCommentField> {
  final TextEditingController _controller = TextEditingController();
  bool _isSending = false;

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    if (widget.onAddComment != null) {
      await widget.onAddComment!(text);
    }

    _controller.clear();
    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Add a comment...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: _isSending
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.send, color: Colors.blue),
            onPressed: _isSending ? null : _sendComment,
          ),
        ],
      ),
    );
  }
}




// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import '../models/post.dart';
// import '../providers/home_post_provider.dart'; // use homePostProvider
//
// class PostWidget extends ConsumerWidget {
//   final Post post;
//   final VoidCallback? onLikeToggle;
//   final Function(String comment)? onAddComment;
//
//   const PostWidget({
//     required this.post,
//     this.onLikeToggle,
//     this.onAddComment,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
//     final isLiked = post.likedBy.contains(currentUserId);
//
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               post.username,
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             const SizedBox(height: 8),
//             Image.network(post.imageUrl, fit: BoxFit.cover),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 IconButton(
//                   icon: Icon(
//                     isLiked ? Icons.favorite : Icons.favorite_border,
//                     color: isLiked ? Colors.red : Colors.grey,
//                   ),
//                   onPressed: onLikeToggle,
//                 ),
//                 Text('${post.likesCount} likes'),
//               ],
//             ),
//             if (post.description.isNotEmpty) ...[
//               Text(post.description),
//               const SizedBox(height: 8),
//             ],
//             ExpansionTile(
//               title: Text('Comments (${post.comments.length})'),
//               children: [
//                 for (final comment in post.comments)
//                   ListTile(
//                     leading: CircleAvatar(
//                       radius: 16,
//                       backgroundColor: Colors.grey.shade300,
//                       backgroundImage: comment.profilePicUrl.isNotEmpty
//                           ? NetworkImage(comment.profilePicUrl)
//                           : null,
//                       child: comment.profilePicUrl.isEmpty
//                           ? const Icon(Icons.person, size: 16, color: Colors.grey)
//                           : null,
//                     ),
//                     title: Text(comment.username),
//                     subtitle: Text(comment.comment),
//                   ),
//                 _AddCommentField(postId: post.id, onAddComment: onAddComment),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _AddCommentField extends ConsumerStatefulWidget {
//   final String postId;
//   final Function(String comment)? onAddComment;
//
//   const _AddCommentField({
//     required this.postId,
//     this.onAddComment,
//     super.key,
//   });
//
//   @override
//   ConsumerState<_AddCommentField> createState() => _AddCommentFieldState();
// }
//
// class _AddCommentFieldState extends ConsumerState<_AddCommentField> {
//   final TextEditingController _controller = TextEditingController();
//   bool _isSending = false;
//
//   void _sendComment() async {
//     final text = _controller.text.trim();
//     if (text.isEmpty || _isSending) return;
//
//     setState(() => _isSending = true);
//
//     if (widget.onAddComment != null) {
//       await widget.onAddComment!(text);
//     }
//
//     _controller.clear();
//     setState(() => _isSending = false);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: TextField(
//             controller: _controller,
//             decoration: const InputDecoration(hintText: 'Add a comment...'),
//           ),
//         ),
//         IconButton(
//           icon: _isSending
//               ? const SizedBox(
//             width: 20,
//             height: 20,
//             child: CircularProgressIndicator(strokeWidth: 2),
//           )
//               : const Icon(Icons.send),
//           onPressed: _isSending ? null : _sendComment,
//         ),
//       ],
//     );
//   }
// }
