import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'connections_list_page.dart';
import 'settings_page.dart';

// ── Dark theme colours ──────────────────────────────────────
const _kBg          = Color(0xFF0F0F0F);
const _kCard        = Color(0xFF1A1A1A);
const _kSurface     = Color(0xFF242424);
const _kPurple      = Color(0xFF7C4DFF);
const _kPurpleLight = Color(0xFF9E6FFF);
const _kText        = Color(0xFFEEEEEE);
const _kSubText     = Color(0xFF888888);
// ────────────────────────────────────────────────────────────

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isUploadingPhoto = false;

  Future<void> _pickAndUploadPhoto(String uid) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: kIsWeb ? null : 80,
    );
    if (picked == null) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final cloudinary = CloudinaryPublic(
        dotenv.env['CLOUDINARY_CLOUD_NAME']!,
        dotenv.env['CLOUDINARY_UPLOAD_PRESET']!,
        cache: false,
      );

      String downloadUrl;

      if (kIsWeb) {
        final Uint8List bytes = await picked.readAsBytes();
        final response = await cloudinary.uploadFile(
          CloudinaryFile.fromBytesData(
            bytes,
            identifier: '$uid.jpg',
            resourceType: CloudinaryResourceType.Image,
            folder: 'profile_photos',
          ),
        );
        downloadUrl = response.secureUrl;
      } else {
        final response = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(
            picked.path,
            resourceType: CloudinaryResourceType.Image,
            folder: 'profile_photos',
          ),
        );
        downloadUrl = response.secureUrl;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'photoUrl': downloadUrl});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Profile photo updated!"),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint("Upload error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Upload failed: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _kBg,
        appBar: AppBar(
          title: const Text(
            "Profile",
            style: TextStyle(
                color: _kText, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          backgroundColor: _kBg,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: _kSubText),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (c) => const SettingsPage()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              onPressed: () => FirebaseAuth.instance.signOut(),
            ),
          ],
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user!.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: _kPurple));
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                  child: Text("User data not found",
                      style: TextStyle(color: _kSubText)));
            }

            var data    = snapshot.data!.data() as Map<String, dynamic>;
            String name     = data['name']       ?? "User";
            String email    = data['email']      ?? "";
            String role     = data['role']       ?? "Student";
            String bio      = data['bio']        ?? "No bio available yet. Click edit to add one!";
            String dept     = data['department'] ?? "General";
            String photoUrl = data['photoUrl']   ?? "";
            String username = data['username']   ?? "@${email.split('@')[0]}";

            return NestedScrollView(
              headerSliverBuilder: (context, _) {
                return [
                  SliverList(
                    delegate: SliverChildListDelegate([
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),

                            // ── Avatar LEFT  |  Stats RIGHT ──
                            Row(
                              children: [
                                // Profile photo
                                GestureDetector(
                                  onTap: _isUploadingPhoto
                                      ? null
                                      : () => _pickAndUploadPhoto(user.uid),
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _kSurface,
                                          border: Border.all(
                                              color: _kPurple, width: 2),
                                          image: photoUrl.isNotEmpty
                                              ? DecorationImage(
                                                  image: NetworkImage(photoUrl),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                        ),
                                        child: photoUrl.isEmpty
                                            ? Center(
                                                child: Text(
                                                  name.isNotEmpty
                                                      ? name[0].toUpperCase()
                                                      : "U",
                                                  style: const TextStyle(
                                                    fontSize: 40,
                                                    fontWeight: FontWeight.bold,
                                                    color: _kPurpleLight,
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                      if (_isUploadingPhoto)
                                        Positioned.fill(
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.black54,
                                            ),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: _kPurpleLight,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (!_isUploadingPhoto)
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            width: 26,
                                            height: 26,
                                            decoration: BoxDecoration(
                                              color: _kPurple,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: _kBg, width: 2),
                                            ),
                                            child: const Icon(
                                              Icons.photo_library,
                                              color: Colors.white,
                                              size: 13,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 30),

                                // Stats centered in remaining space
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      // Posts
                                      StreamBuilder<QuerySnapshot>(
                                        stream: FirebaseFirestore.instance
                                            .collection('posts')
                                            .where('uid', isEqualTo: user.uid)
                                            .snapshots(),
                                        builder: (context, postSnapshot) {
                                          String count = "0";
                                          if (postSnapshot.hasData) {
                                            count = postSnapshot
                                                .data!.docs.length
                                                .toString();
                                          }
                                          return _buildStatItem(
                                              "Posts", count, null);
                                        },
                                      ),
                                      const SizedBox(width: 30),
                                      // Connects
                                      StreamBuilder<QuerySnapshot>(
                                        stream: FirebaseFirestore.instance
                                            .collection('users')
                                            .doc(user.uid)
                                            .collection('connections')
                                            .snapshots(),
                                        builder: (context, connSnapshot) {
                                          String count = "0";
                                          if (connSnapshot.hasData) {
                                            count = connSnapshot
                                                .data!.docs.length
                                                .toString();
                                          }
                                          return _buildStatItem(
                                              "Connects", count, () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ConnectionsListPage(
                                                        userId: user.uid),
                                              ),
                                            );
                                          });
                                        },
                                      ),
                                      const SizedBox(width: 30),
                                      // Videos
                                      _buildStatItem("Videos", "0", null),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),

                            // Name
                            Text(name,
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: _kText)),
                            const SizedBox(height: 2),
                            Text(username,
                                style: const TextStyle(
                                    color: _kSubText, fontSize: 13)),
                            const SizedBox(height: 10),

                            // Badges
                            Row(children: [
                              _buildBadge(role, _kPurple),
                              const SizedBox(width: 8),
                              _buildBadge(dept, const Color(0xFF37474F)),
                            ]),
                            const SizedBox(height: 14),

                            // Bio
                            Text(bio,
                                style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                    color: _kSubText)),
                            const SizedBox(height: 20),

                            // Edit Profile button
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton(
                                onPressed: () => _showEditProfileDialog(
                                    context, data, user.uid),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: _kPurple),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                  foregroundColor: _kPurpleLight,
                                ),
                                child: const Text("Edit Profile",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ];
              },
              body: Column(
                children: [
                  Container(
                    color: _kCard,
                    child: const TabBar(
                      labelColor: _kPurpleLight,
                      unselectedLabelColor: _kSubText,
                      indicatorColor: _kPurple,
                      indicatorWeight: 3,
                      labelStyle: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                      tabs: [
                        Tab(text: "All Posts"),
                        Tab(text: "Photos"),
                        Tab(text: "Videos"),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildPostsGrid(user.uid, null),
                        _buildPostsGrid(user.uid, 'image'),
                        _buildPostsGrid(user.uid, 'video'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPostsGrid(String uid, String? mediaType) {
    Query query = FirebaseFirestore.instance
        .collection('posts')
        .where('uid', isEqualTo: uid)
        .orderBy('timestamp', descending: true);

    if (mediaType != null) {
      query = query.where('mediaType', isEqualTo: mediaType);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: _kPurple));
        }
        if (snapshot.hasError) {
          debugPrint("FIRESTORE ERROR: ${snapshot.error}");
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Error loading posts.\n${snapshot.error}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState("No ${mediaType ?? 'posts'} shared yet");
        }

        return GridView.builder(
          padding: const EdgeInsets.all(2),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var post = snapshot.data!.docs[index];
            bool isVideo = post['mediaType'] == 'video';
            String url = post['mediaUrl'];

            return Container(
              color: _kSurface,
              child: isVideo
                  ? const Center(
                      child: Icon(Icons.play_circle_fill,
                          color: _kPurpleLight, size: 40))
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 1, color: _kPurple));
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                              child: Icon(Icons.error, color: _kSubText)),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatItem(String label, String count, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(count,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _kText)),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(color: _kSubText, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: color == _kPurple ? _kPurpleLight : Colors.blueGrey[200],
            fontWeight: FontWeight.bold,
            fontSize: 12),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.camera_alt_outlined, size: 50, color: _kSubText),
          const SizedBox(height: 10),
          Text(message, style: const TextStyle(color: _kSubText)),
        ],
      ),
    );
  }

  void _showEditProfileDialog(
      BuildContext context, Map<String, dynamic> data, String uid) {
    final bioController =
        TextEditingController(text: data['bio'] ?? "");
    final deptController =
        TextEditingController(text: data['department'] ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Edit Profile",
            style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: deptController,
              style: const TextStyle(color: _kText),
              decoration: InputDecoration(
                labelText: "Department (e.g., CS, IT)",
                labelStyle: const TextStyle(color: _kSubText),
                filled: true,
                fillColor: _kSurface,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _kPurple),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioController,
              maxLines: 3,
              style: const TextStyle(color: _kText),
              decoration: InputDecoration(
                labelText: "Bio",
                labelStyle: const TextStyle(color: _kSubText),
                filled: true,
                fillColor: _kSurface,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _kPurple),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel",
                  style: TextStyle(color: _kSubText))),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .update({
                'bio': bioController.text.trim(),
                'department': deptController.text.trim(),
              });
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _kPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Save",
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}