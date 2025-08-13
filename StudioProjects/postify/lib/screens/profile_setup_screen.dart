import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:postify/screens/home_root.dart';
import '../providers/profile_setup_provider.dart';

class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key});

  Future<void> _pickImage(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      ref.read(profileSetupProvider.notifier).setImage(File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileSetupProvider);
    final notifier = ref.read(profileSetupProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile Setup"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Profile Picture Picker
              GestureDetector(
                onTap: () => _pickImage(context, ref),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: state.imageFile != null
                      ? FileImage(state.imageFile!)
                      : null,
                  child: state.imageFile == null
                      ? const Icon(Icons.camera_alt, size: 36, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(height: 25),

              // Username Field
              TextField(
                decoration: InputDecoration(
                  labelText: "Username",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                onChanged: notifier.setUsername,
              ),
              const SizedBox(height: 16),

              // Bio Field
              TextField(
                decoration: InputDecoration(
                  labelText: "Bio",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.info_outline),
                ),
                maxLines: 3,
                onChanged: notifier.setBio,
              ),
              const SizedBox(height: 20),

              // Error Message
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    state.error!,
                    style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                  ),
                ),

              const Spacer(),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: state.loading
                      ? null
                      : () async {
                    final success = await notifier.saveProfile();
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile saved successfully!')),
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeRoot()),
                      );
                    } else if (state.error != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.error!)),
                      );
                    }
                  },
                  child: state.loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Save Profile",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:postify/screens/home_root.dart';
// import 'package:postify/screens/login_screen.dart';
// import '../providers/auth_provider.dart';
// import '../providers/profile_setup_provider.dart';
//
// class ProfileSetupScreen extends ConsumerWidget {
//   const ProfileSetupScreen({super.key});
//
//   Future<void> _pickImage(BuildContext context, WidgetRef ref) async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery);
//     if (picked != null) {
//       ref.read(profileSetupProvider.notifier).setImage(File(picked.path));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(profileSetupProvider);
//     final notifier = ref.read(profileSetupProvider.notifier);
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Profile Setup"),
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               GestureDetector(
//                 onTap: () => _pickImage(context, ref),
//                 child: CircleAvatar(
//                   radius: 45,
//                   backgroundImage: state.imageFile != null
//                       ? FileImage(state.imageFile!)
//                       : null,
//                   child: state.imageFile == null
//                       ? const Icon(Icons.camera_alt, size: 32)
//                       : null,
//                 ),
//               ),
//               const SizedBox(height: 20),
//
//               TextField(
//                 decoration: const InputDecoration(labelText: "Username"),
//                 onChanged: notifier.setUsername,
//               ),
//               const SizedBox(height: 12),
//
//               TextField(
//                 decoration: const InputDecoration(labelText: "Bio"),
//                 maxLines: 3,
//                 onChanged: notifier.setBio,
//               ),
//               const SizedBox(height: 20),
//
//               if (state.error != null)
//                 Text(
//                   state.error!,
//                   style: const TextStyle(color: Colors.red),
//                 ),
//
//               const Spacer(),
//
//               ElevatedButton(
//                 onPressed: state.loading
//                     ? null
//                     : () async {
//                   final success = await notifier.saveProfile();
//                   if (success && context.mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('Profile saved successfully!')),
//                     );
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(builder: (_) => const HomeRoot()),
//                     );
//                   }
//                   else if (state.error != null && context.mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text(state.error!)),
//                     );
//                   }
//                 },
//                 child: state.loading
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Text("Save Profile"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
