import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:postify/providers/auth_provider.dart';
import 'package:postify/screens/profile_screen.dart';
import 'package:postify/screens/login_screen.dart';
import 'home_screen.dart';
import 'create_post_screen.dart';
import 'trending_screen.dart';

class HomeRoot extends ConsumerStatefulWidget {
  const HomeRoot({super.key});

  @override
  ConsumerState<HomeRoot> createState() => _HomeRootState();
}

class _HomeRootState extends ConsumerState<HomeRoot> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    CreatePostScreen(),
    TrendingScreen(),
  ];

  void _logout() async {
    await ref.read(authControllerProvider).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final authStateAsync = ref.watch(authStateProvider);

    return authStateAsync.when(
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          });
          return const SizedBox.shrink();
        }

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            backgroundColor: Colors.blueAccent,
            elevation: 0,
            title: const Text(
              'Postify',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            actions: [
              if (user.photoURL != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CircleAvatar(
                    backgroundImage: NetworkImage(user.photoURL!),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.person, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
                tooltip: 'Profile',
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: _logout,
                tooltip: 'Logout',
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _screens[_currentIndex],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            selectedItemColor: Colors.blueAccent,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline),
                label: 'Create',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.trending_up),
                label: 'Trending',
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(
          child: Text(
            'Error: $error',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ),
    );
  }
}




// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:postify/providers/auth_provider.dart';
// import 'package:postify/screens/profile_screen.dart';
// import 'package:postify/screens/login_screen.dart'; // import LoginScreen
// import 'home_screen.dart';
// import 'create_post_screen.dart';
// import 'trending_screen.dart';
//
// class HomeRoot extends ConsumerStatefulWidget {
//   const HomeRoot({super.key});
//
//   @override
//   ConsumerState<HomeRoot> createState() => _HomeRootState();
// }
//
// class _HomeRootState extends ConsumerState<HomeRoot> {
//   int _currentIndex = 0;
//
//   final List<Widget> _screens = const [
//     HomeScreen(),
//     CreatePostScreen(),
//     TrendingScreen(),
//   ];
//
//   void _logout() async {
//     await ref.read(authControllerProvider).signOut();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final authStateAsync = ref.watch(authStateProvider);
//
//     return authStateAsync.when(
//       data: (user) {
//         if (user == null) {
//           // User not logged in - redirect to LoginScreen
//           // Use WidgetsBinding to avoid setState during build
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             Navigator.of(context).pushReplacement(
//               MaterialPageRoute(builder: (_) => const LoginScreen()),
//             );
//           });
//           return const SizedBox.shrink(); // temporary empty widget
//         }
//
//         // User logged in - show normal HomeRoot UI
//         return Scaffold(
//           appBar: AppBar(
//             title: const Text('Postify'),
//             actions: [
//               if (user.photoURL != null)
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8),
//                   child: CircleAvatar(
//                     backgroundImage: NetworkImage(user.photoURL!),
//                   ),
//                 ),
//               IconButton(
//                 icon: const Icon(Icons.person),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (_) => const ProfileScreen()),
//                   );
//                 },
//                 tooltip: 'Profile',
//               ),
//               IconButton(
//                 icon: const Icon(Icons.logout),
//                 onPressed: _logout,
//                 tooltip: 'Logout',
//               ),
//             ],
//           ),
//           body: _screens[_currentIndex],
//           bottomNavigationBar: BottomNavigationBar(
//             currentIndex: _currentIndex,
//             onTap: (index) => setState(() => _currentIndex = index),
//             items: const [
//               BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//               BottomNavigationBarItem(icon: Icon(Icons.create), label: 'Create Post'),
//               BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Trending'),
//             ],
//           ),
//         );
//       },
//       loading: () => const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       ),
//       error: (error, _) => Scaffold(
//         body: Center(child: Text('Error: $error')),
//       ),
//     );
//   }
// }
