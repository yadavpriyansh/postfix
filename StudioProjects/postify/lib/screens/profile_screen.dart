import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/post_provider.dart';
import '../providers/profile_provider.dart';
import 'profile_setup_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _refreshUserData() async {
    ref.refresh(userProfileProvider);
    ref.refresh(userPostsProvider);
  }

  void _navigateToEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
    ).then((_) => _refreshUserData());
  }

  @override
  void initState() {
    super.initState();
    _refreshUserData();
  }

  Widget _buildLabelValue(String label, IconData icon, Widget valueWidget) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.grey, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          valueWidget,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userDataAsync = ref.watch(userProfileProvider);
    final userPostsAsync = ref.watch(userPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Profile',
            onPressed: _navigateToEditProfile,
          ),
        ],
      ),
      body: userDataAsync.when(
        data: (data) {
          if (data == null) {
            return const Center(child: Text('User data not found'));
          }

          final profilePicUrl = data['profilePicUrl'] as String;
          final username = data['username'] as String;
          final bio = data['bio'] as String;
          final email = data['email'] as String;

          return RefreshIndicator(
            onRefresh: _refreshUserData,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Profile picture
                Center(
                  child: CircleAvatar(
                    radius: 70,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage:
                    profilePicUrl.isNotEmpty ? NetworkImage(profilePicUrl) : null,
                    child: profilePicUrl.isEmpty
                        ? const Icon(Icons.person, size: 70, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(height: 24),

                // Username
                _buildLabelValue(
                  'Username',
                  Icons.person_outline,
                  Text(username, style: const TextStyle(fontSize: 18)),
                ),

                // Bio
                if (bio.isNotEmpty)
                  _buildLabelValue(
                    'Bio',
                    Icons.info_outline,
                    Text(
                      bio,
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ),

                // Email
                _buildLabelValue(
                  'Email',
                  Icons.email_outlined,
                  Text(email, style: const TextStyle(fontSize: 16)),
                ),

                const Divider(height: 40),

                // My Posts Section
                const Text(
                  'My Posts',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                userPostsAsync.when(
                  data: (posts) {
                    if (posts.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text('No posts yet'),
                      );
                    }

                    return Column(
                      children: posts.map((post) {
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                post.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              post.caption,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              post.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await ref
                                    .read(postProvider.notifier)
                                    .deletePost(post.id);
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                  loading: () =>
                  const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Error loading posts: $e'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}






// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/post_provider.dart';
// import '../providers/profile_provider.dart';
// import 'profile_setup_screen.dart'; // Adjust import path if needed
//
// class ProfileScreen extends ConsumerStatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
// }
//
//
// class _ProfileScreenState extends ConsumerState<ProfileScreen> {
//   Future<void> _refreshUserData() async {
//     ref.refresh(userProfileProvider);
//   }
//
//   void _navigateToEditProfile() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
//     ).then((_) => _refreshUserData());
//   }
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     _refreshUserData();
//   }
//
//   Widget _buildLabelValue(String label, IconData icon, Widget valueWidget) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(icon, color: Colors.grey, size: 20),
//               const SizedBox(width: 6),
//               Text(label,
//                   style: const TextStyle(
//                       fontWeight: FontWeight.bold, color: Colors.grey)),
//             ],
//           ),
//           const SizedBox(height: 4),
//           valueWidget,
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final userDataAsync = ref.watch(userProfileProvider);
//     final userPostsAsync = ref.watch(userPostsProvider);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Profile'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.edit),
//             tooltip: 'Edit Profile',
//             onPressed: _navigateToEditProfile,
//           ),
//         ],
//       ),
//       body: userDataAsync.when(
//         data: (data) {
//           if (data == null) {
//             return const Center(child: Text('User data not found'));
//           }
//
//           final profilePicUrl = data['profilePicUrl'] as String;
//           final username = data['username'] as String;
//           final bio = data['bio'] as String;
//           final email = data['email'] as String;
//
//           return RefreshIndicator(
//             onRefresh: _refreshUserData,
//             child: ListView(
//               padding: const EdgeInsets.all(20),
//               children: [
//                 Center(
//                   child: CircleAvatar(
//                     radius: 70,
//                     backgroundColor: Colors.grey.shade300,
//                     backgroundImage: profilePicUrl.isNotEmpty
//                         ? NetworkImage(profilePicUrl)
//                         : null,
//                     child: profilePicUrl.isEmpty
//                         ? const Icon(Icons.person, size: 70, color: Colors.white)
//                         : null,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 _buildLabelValue(
//                   'Username',
//                   Icons.person_outline,
//                   Text(username, style: const TextStyle(fontSize: 18)),
//                 ),
//                 if (bio.isNotEmpty)
//                   _buildLabelValue(
//                     'Bio',
//                     Icons.info_outline,
//                     Text(bio,
//                         style: const TextStyle(fontSize: 16, color: Colors.black87)),
//                   ),
//                 _buildLabelValue(
//                   'Email',
//                   Icons.email_outlined,
//                   Text(email, style: const TextStyle(fontSize: 16)),
//                 ),
//
//                 const Divider(height: 40),
//                 const Text('My Posts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//
//                 userPostsAsync.when(
//                   data: (posts) {
//                     if (posts.isEmpty) {
//                       return const Padding(
//                         padding: EdgeInsets.only(top: 16),
//                         child: Text('No posts yet'),
//                       );
//                     }
//
//                     return Column(
//                       children: posts.map((post) {
//                         return Card(
//                           margin: const EdgeInsets.symmetric(vertical: 8),
//                           child: ListTile(
//                             leading: Image.network(post.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
//                             title: Text(post.caption),
//                             subtitle: Text(post.description),
//                             trailing: IconButton(
//                               icon: const Icon(Icons.delete, color: Colors.red),
//                               onPressed: () async {
//                                 await ref.read(postProvider.notifier).deletePost(post.id);
//                               },
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     );
//                   },
//                   loading: () => const Center(child: CircularProgressIndicator()),
//                   error: (e, _) => Text('Error loading posts: $e'),
//                 ),
//               ],
//             ),
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (e, _) => Center(child: Text('Error: $e')),
//       ),
//     );
//   }
// }
