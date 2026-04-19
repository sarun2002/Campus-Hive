import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/cloudinary_service.dart';
import '../widgets/video_player_item.dart';

const _kBg      = Color(0xFF0D0D0D);
const _kCard    = Color(0xFF1A1A1A);
const _kSurface = Color(0xFF242424);
const _kPurple  = Color(0xFF7C4DFF);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF888888);

class AddPostPage extends StatefulWidget {
  const AddPostPage({super.key});

  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {
  final TextEditingController _captionController = TextEditingController();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedFile;
  bool _isVideo = false;
  bool _isUploading = false;

  // Pick Image
  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedFile = File(image.path);
        _isVideo = false;
      });
    }
  }

  // Pick Video
  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      setState(() {
        _selectedFile = File(video.path);
        _isVideo = true;
      });
    }
  }

  // Upload to Cloudinary & Save to Firebase
  Future<void> _uploadPost() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a file first!")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      print("DEBUG: Starting Upload...");

      String? mediaUrl;

      if (_isVideo) {
        mediaUrl = await _cloudinaryService.uploadVideo(XFile(_selectedFile!.path));
      } else {
        mediaUrl = await _cloudinaryService.uploadImage(XFile(_selectedFile!.path));
      }

      print("DEBUG: Cloudinary URL: $mediaUrl");

      if (mediaUrl == null) throw "Cloudinary upload failed";

      final user = FirebaseAuth.instance.currentUser!;
      var userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userSnapshot.exists) throw "User profile not found";

      Map<String, dynamic> userData =
          userSnapshot.data() as Map<String, dynamic>;

      String userName  = userData['name']     ?? "Unknown";
      String userPhoto = userData['photoUrl'] ?? "";
      String userRole  = userData['role']     ?? "Student";

      await FirebaseFirestore.instance.collection('posts').add({
        'uid':       user.uid,
        'username':  userName,
        'userPhoto': userPhoto,
        'userRole':  userRole,
        'caption':   _captionController.text.trim(),
        'mediaUrl':  mediaUrl,
        'mediaType': _isVideo ? 'video' : 'image',
        'likes':     [],
        'timestamp': Timestamp.now(),
      });

      print("DEBUG: Firestore Save Success");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Post Uploaded Successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _selectedFile = null;
          _captionController.clear();
        });
      }
    } catch (e) {
      print("ERROR: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        title: const Text(
          "New Post",
          style: TextStyle(color: _kText, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: _kBg,
        foregroundColor: _kText,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withOpacity(0.08)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _isUploading ? null : _uploadPost,
              style: TextButton.styleFrom(
                backgroundColor: _kPurple,
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white38,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      "POST",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // ── Caption Input ──────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.07)),
              ),
              child: TextField(
                controller: _captionController,
                maxLines: 4,
                style: const TextStyle(color: Colors.black, fontSize: 15, height: 1.5),
                decoration: InputDecoration(
                  hintText: "What's on your mind?",
                  hintStyle: const TextStyle(color: Colors.black45, fontSize: 15),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _kPurple, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.07)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── File Preview ───────────────────────────────────────
            if (_selectedFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _isVideo
                    ? VideoPlayerItem(videoFile: _selectedFile!)
                    : Container(
                        height: 280,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _kSurface,
                          borderRadius: BorderRadius.circular(14),
                          image: DecorationImage(
                            image: FileImage(_selectedFile!),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
              ),

            if (_selectedFile != null) const SizedBox(height: 20),

            // ── Upload Progress ────────────────────────────────────
            if (_isUploading)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _kCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _kPurple.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          color: _kPurple, strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Uploading to Cloud...",
                      style: TextStyle(color: _kSubText, fontSize: 14),
                    ),
                  ],
                ),
              )
            else ...[
              // ── Media Pick Buttons ─────────────────────────────
              const Text(
                "ADD MEDIA",
                style: TextStyle(
                  color: _kSubText,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Photo button
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: _kCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _kPurple.withOpacity(0.3), width: 1),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.image_outlined, color: _kPurple, size: 28),
                            SizedBox(height: 8),
                            Text(
                              "Photo",
                              style: TextStyle(
                                color: _kPurple,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Video button
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickVideo,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: _kCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: Colors.pinkAccent.withOpacity(0.3),
                              width: 1),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.videocam_outlined,
                                color: Colors.pinkAccent, size: 28),
                            SizedBox(height: 8),
                            Text(
                              "Video",
                              style: TextStyle(
                                color: Colors.pinkAccent,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}