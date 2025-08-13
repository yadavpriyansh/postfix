import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/post_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  File? imageFile;
  final TextEditingController captionController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  Future<void> pickImage() async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera, color: Colors.blue),
              title: const Text('Take a Photo'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                );
                if (picked != null) {
                  setState(() => imageFile = File(picked.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final picked = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70,
                );
                if (picked != null) {
                  setState(() => imageFile = File(picked.path));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> submit() async {
    if (imageFile == null) {
      _showSnack('Please select an image');
      return;
    }
    if (captionController.text.trim().isEmpty) {
      _showSnack('Caption cannot be empty');
      return;
    }

    final notifier = ref.read(postProvider.notifier);
    final success = await notifier.createPost(
      imageFile: imageFile!,
      caption: captionController.text.trim(),
      description: descriptionController.text.trim(),
    );

    if (success) {
      _showSnack('Post created successfully', isSuccess: true);
      setState(() {
        imageFile = null;
        captionController.clear();
        descriptionController.clear();
      });
    } else {
      final error = ref.read(postProvider).error ?? 'Failed to create post';
      _showSnack(error);
    }
  }

  void _showSnack(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postState = ref.watch(postProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: imageFile == null
                    ? const Icon(Icons.add_a_photo, size: 50, color: Colors.grey)
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(imageFile!, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: captionController,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: 'Caption',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: postState.loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: submit,
                icon: const Icon(Icons.send),
                label: const Text(
                  'Post',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}





// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:image_picker/image_picker.dart';
//
// import '../providers/post_provider.dart';
//
// class CreatePostScreen extends ConsumerStatefulWidget {
//   const CreatePostScreen({super.key});
//
//   @override
//   ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
// }
//
// class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
//   File? imageFile;
//   final TextEditingController captionController = TextEditingController();
//   final TextEditingController descriptionController = TextEditingController();
//
//   Future<void> pickImage() async {
//     final picker = ImagePicker();
//
//     // Show a bottom sheet to choose between camera or gallery
//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return SafeArea(
//           child: Wrap(
//             children: [
//               ListTile(
//                 leading: const Icon(Icons.photo_camera),
//                 title: const Text('Take a Photo'),
//                 onTap: () async {
//                   Navigator.pop(context);
//                   final picked = await picker.pickImage(
//                     source: ImageSource.camera,
//                     imageQuality: 70,
//                   );
//                   if (picked != null) {
//                     setState(() {
//                       imageFile = File(picked.path);
//                     });
//                   }
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.photo_library),
//                 title: const Text('Choose from Gallery'),
//                 onTap: () async {
//                   Navigator.pop(context);
//                   final picked = await picker.pickImage(
//                     source: ImageSource.gallery,
//                     imageQuality: 70,
//                   );
//                   if (picked != null) {
//                     setState(() {
//                       imageFile = File(picked.path);
//                     });
//                   }
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//
//   void submit() async {
//     if (imageFile == null) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an image')));
//       return;
//     }
//     if (captionController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Caption cannot be empty')));
//       return;
//     }
//
//     final notifier = ref.read(postProvider.notifier);
//     final success = await notifier.createPost(
//       imageFile: imageFile!,
//       caption: captionController.text.trim(),
//       description: descriptionController.text.trim(),
//     );
//
//     if (success) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Post created successfully'), duration: Duration(seconds: 2)),
//       );
//       setState(() {
//         imageFile = null;
//         captionController.clear();
//         descriptionController.clear();
//       });
//     } else {
//       final error = ref.read(postProvider).error ?? 'Failed to create post';
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final postState = ref.watch(postProvider);
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create Post')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             GestureDetector(
//               onTap: pickImage,
//               child: Container(
//                 height: 200,
//                 width: double.infinity,
//                 color: Colors.grey[300],
//                 child: imageFile == null
//                     ? const Icon(Icons.add_a_photo, size: 50, color: Colors.grey)
//                     : Image.file(imageFile!, fit: BoxFit.cover),
//               ),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: captionController,
//               maxLength: 100,
//               decoration: const InputDecoration(
//                 labelText: 'Caption',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: descriptionController,
//               maxLines: 3,
//               decoration: const InputDecoration(
//                 labelText: 'Description (optional)',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 20),
//             postState.loading
//                 ? const CircularProgressIndicator()
//                 : ElevatedButton(
//               onPressed: submit,
//               child: const Text('Post'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
