import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../admin_panel_page.dart';
import '../widgets/video_player_item.dart';

class FeedPage extends StatelessWidget {
  final String userRole;

  const FeedPage({super.key, required this.userRole});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      // ✅ No AppBar here — handled by MainLayout
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('posts')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFFFFD600)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.dynamic_feed, size: 60, color: Colors.grey[700]),
                  const SizedBox(height: 10),
                  const Text("No posts yet. Be the first!",
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var post = doc.data() as Map<String, dynamic>;
              return _PostCard(
                postId: doc.id,
                post: post,
                userRole: userRole,
              );
            },
          );
        },
      ),
    );
  }
}

// ── Stateful Post Card ──────────────────────────────────────────────────────
class _PostCard extends StatefulWidget {
  final String postId;
  final Map<String, dynamic> post;
  final String userRole;

  const _PostCard({
    required this.postId,
    required this.post,
    required this.userRole,
  });

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  final currentUser = FirebaseAuth.instance.currentUser;
  final _commentController = TextEditingController();

  bool get _isLiked =>
      (widget.post['likes'] as List<dynamic>? ?? [])
          .contains(currentUser?.uid);

  bool get _isSaved =>
      (widget.post['saves'] as List<dynamic>? ?? [])
          .contains(currentUser?.uid);

  int get _likeCount =>
      (widget.post['likes'] as List<dynamic>? ?? []).length;

  bool get _isOwner => widget.post['uid'] == currentUser?.uid;

  Future<void> _toggleLike() async {
    final ref = FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId);

    if (_isLiked) {
      await ref.update({
        'likes': FieldValue.arrayRemove([currentUser!.uid])
      });
    } else {
      await ref.update({
        'likes': FieldValue.arrayUnion([currentUser!.uid])
      });
    }
  }

  Future<void> _toggleSave() async {
    final ref = FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId);

    if (_isSaved) {
      await ref.update({
        'saves': FieldValue.arrayRemove([currentUser!.uid])
      });
    } else {
      await ref.update({
        'saves': FieldValue.arrayUnion([currentUser!.uid])
      });
    }
  }

  void _showPostOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            if (_isOwner) ...[
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text("Delete Post",
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(context);
                },
              ),
              const Divider(color: Color(0xFF2E2E2E), height: 1),
            ],
            ListTile(
              leading:
                  const Icon(Icons.flag_outlined, color: Colors.white70),
              title: const Text("Report Post",
                  style: TextStyle(color: Colors.white70)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.close, color: Colors.white38),
              title: const Text("Cancel",
                  style: TextStyle(color: Colors.white38)),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Post?",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          "This will permanently delete your post. This action cannot be undone.",
          style: TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel",
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseFirestore.instance
                  .collection('posts')
                  .doc(widget.postId)
                  .delete();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Post deleted successfully")),
                );
              }
            },
            child: const Text("Delete",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const Text(
                  "Comments",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                const Divider(color: Color(0xFF2E2E2E)),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('posts')
                        .doc(widget.postId)
                        .collection('comments')
                        .orderBy('timestamp', descending: false)
                        .snapshots(),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFFFFD600)));
                      }
                      if (!snap.hasData || snap.data!.docs.isEmpty) {
                        return const Center(
                          child: Text("No comments yet. Be the first!",
                              style: TextStyle(color: Colors.grey)),
                        );
                      }
                      return ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        children: snap.data!.docs.map((doc) {
                          var c = doc.data() as Map<String, dynamic>;
                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.grey[700],
                                  backgroundImage:
                                      (c['userPhoto'] ?? '').isNotEmpty
                                          ? NetworkImage(c['userPhoto'])
                                          : null,
                                  child: (c['userPhoto'] ?? '').isEmpty
                                      ? Text(
                                          (c['username'] ?? 'U')[0]
                                              .toUpperCase(),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c['username'] ?? 'Unknown',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c['text'] ?? '',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: 12,
                    right: 12,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 12,
                    top: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Add a comment...",
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            filled: true,
                            fillColor: const Color(0xFF2E2E2E),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          final text = _commentController.text.trim();
                          if (text.isEmpty) return;
                          _commentController.clear();

                          final userDoc = await FirebaseFirestore.instance
                              .collection('users')
                              .doc(currentUser!.uid)
                              .get();
                          final userData = userDoc.data()
                                  as Map<String, dynamic>? ??
                              {};

                          await FirebaseFirestore.instance
                              .collection('posts')
                              .doc(widget.postId)
                              .collection('comments')
                              .add({
                            'text': text,
                            'uid': currentUser!.uid,
                            'username': userData['name'] ??
                                currentUser!.displayName ??
                                'User',
                            'userPhoto': userData['photoUrl'] ??
                                currentUser!.photoURL ??
                                '',
                            'timestamp': FieldValue.serverTimestamp(),
                          });

                          await FirebaseFirestore.instance
                              .collection('posts')
                              .doc(widget.postId)
                              .update({
                            'commentCount': FieldValue.increment(1),
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFD600),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.send,
                              color: Colors.black, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String userPhoto = widget.post['userPhoto'] ?? "";
    String username = widget.post['username'] ?? "Unknown";
    String role = widget.post['userRole'] ?? "Student";
    String mediaUrl = widget.post['mediaUrl'] ?? "";
    String caption = widget.post['caption'] ?? "";
    String mediaType = widget.post['mediaType'] ?? "image";
    int commentCount = widget.post['commentCount'] ?? 0;

    String timeString = "";
    if (widget.post['timestamp'] != null) {
      Timestamp t = widget.post['timestamp'];
      timeString = DateFormat('MMM d, h:mm a').format(t.toDate());
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey[800],
                  backgroundImage:
                      userPhoto.isNotEmpty ? NetworkImage(userPhoto) : null,
                  child: userPhoto.isEmpty
                      ? Text(username[0].toUpperCase(),
                          style: const TextStyle(color: Colors.white))
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        username.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      ),
                      Text(
                        "$role • $timeString",
                        style:
                            TextStyle(color: Colors.grey[500], fontSize: 11),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showPostOptions(context),
                  child: const Icon(Icons.more_horiz,
                      color: Colors.grey, size: 20),
                ),
              ],
            ),
          ),

          // Caption
          if (caption.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Text(caption,
                  style:
                      const TextStyle(color: Colors.white, fontSize: 14)),
            ),

          // Media
          if (mediaUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.zero,
              child: mediaType == 'video'
                  ? VideoPlayerItem(videoUrl: mediaUrl)
                  : Image.network(
                      mediaUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 250,
                          color: const Color(0xFF2A2A2A),
                          child: const Center(
                              child: CircularProgressIndicator(
                                  color: Color(0xFFFFD600))),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                        height: 250,
                        color: const Color(0xFF2A2A2A),
                        child: const Center(
                            child: Icon(Icons.broken_image,
                                color: Colors.grey, size: 48)),
                      ),
                    ),
            ),

          // Actions
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: _toggleLike,
                  child: Row(
                    children: [
                      Icon(
                        _isLiked ? Icons.favorite : Icons.favorite_border,
                        color: _isLiked
                            ? const Color(0xFFFFD600)
                            : Colors.white70,
                        size: 26,
                      ),
                      const SizedBox(width: 4),
                      Text('$_likeCount',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                GestureDetector(
                  onTap: () => _showComments(context),
                  child: Row(
                    children: [
                      const Icon(Icons.chat_bubble_outline,
                          color: Colors.white70, size: 24),
                      const SizedBox(width: 4),
                      Text('$commentCount',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                GestureDetector(
                  onTap: () {},
                  child: const Icon(Icons.send_outlined,
                      color: Colors.white70, size: 24),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _toggleSave,
                  child: Icon(
                    _isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: _isSaved
                        ? const Color(0xFFFFD600)
                        : Colors.white70,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}