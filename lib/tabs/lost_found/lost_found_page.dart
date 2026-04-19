import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'add_lost_found_page.dart';

const _kBg      = Color(0xFF0D0D0D);
const _kCard    = Color(0xFF1A1A1A);
const _kSurface = Color(0xFF242424);
const _kPurple  = Color(0xFF7C4DFF);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF888888);

class LostFoundPage extends StatefulWidget {
  final String userRole;
  const LostFoundPage({super.key, required this.userRole});

  @override
  State<LostFoundPage> createState() => _LostFoundPageState();
}

class _LostFoundPageState extends State<LostFoundPage> {
  String _filter = 'All'; // All, Lost, Found

  bool get _canPost =>
      widget.userRole == 'Student' || widget.userRole == 'Teacher';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        title: const Text(
          "Lost & Found",
          style: TextStyle(
              color: _kText, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: _kBg,
        foregroundColor: _kText,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white.withOpacity(0.08)),
        ),
      ),
      body: Column(
        children: [
          // ── Filter Chips ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                _buildFilterChip('All', Icons.list_alt_outlined),
                const SizedBox(width: 10),
                _buildFilterChip('Lost', Icons.search_off_outlined),
                const SizedBox(width: 10),
                _buildFilterChip('Found', Icons.check_circle_outline),
              ],
            ),
          ),

          // ── List ──────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('lost_found')
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: _kPurple, strokeWidth: 2.5),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                var docs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  if (_filter == 'All') return true;
                  return data['type'] == _filter;
                }).toList();

                if (docs.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;
                    String docId = docs[index].id;
                    return _buildLostFoundCard(data, docId);
                  },
                );
              },
            ),
          ),
        ],
      ),

      // ── FAB ──────────────────────────────────────────────────────
      floatingActionButton: _canPost
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (c) => const AddLostFoundPage(),
                ),
              ),
              backgroundColor: _kPurple,
              elevation: 6,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Report Item",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  // ── Filter Chip ────────────────────────────────────────────────────────────
  Widget _buildFilterChip(String label, IconData icon) {
    final bool isSelected = _filter == label;
    Color chipColor = label == 'Lost'
        ? Colors.redAccent
        : label == 'Found'
            ? Colors.green
            : _kPurple;

    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? chipColor.withOpacity(0.15) : _kCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? chipColor : Colors.white.withOpacity(0.1),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 15,
                color: isSelected ? chipColor : _kSubText),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? chipColor : _kSubText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Card ───────────────────────────────────────────────────────────────────
  Widget _buildLostFoundCard(Map<String, dynamic> data, String docId) {
    final currentUser = FirebaseAuth.instance.currentUser;
    bool isOwner = data['uid'] == currentUser?.uid;
    bool isLost = data['type'] == 'Lost';
    Color typeColor = isLost ? Colors.redAccent : Colors.green;
    String imageUrl = data['imageUrl'] ?? '';
    String title = data['title'] ?? 'Untitled';
    String description = data['description'] ?? '';
    String location = data['location'] ?? '';
    String contact = data['contact'] ?? '';
    String postedBy = data['postedBy'] ?? 'Unknown';
    String userPhoto = data['userPhoto'] ?? '';

    String dateStr = '';
    if (data['date'] != null) {
      dateStr = DateFormat('MMM d, yyyy').format(
        (data['date'] as dynamic).toDate(),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image ──────────────────────────────────────────────
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                imageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: _kSurface,
                  child: const Center(
                    child: Icon(Icons.broken_image_outlined,
                        color: Colors.white24, size: 48),
                  ),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Type badge + title ──────────────────────────
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: typeColor.withOpacity(0.4), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isLost
                                ? Icons.search_off_outlined
                                : Icons.check_circle_outline,
                            color: typeColor,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            data['type'] ?? 'Lost',
                            style: TextStyle(
                              color: typeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: _kText,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Delete if owner
                    if (isOwner)
                      GestureDetector(
                        onTap: () => _confirmDelete(docId),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: Colors.redAccent, size: 18),
                        ),
                      ),
                  ],
                ),

                // ── Description ─────────────────────────────────
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    description,
                    style: const TextStyle(
                        color: _kSubText, fontSize: 13, height: 1.5),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(color: Colors.white10, height: 1),
                const SizedBox(height: 12),

                // ── Location ────────────────────────────────────
                if (location.isNotEmpty)
                  _buildInfoRow(
                      Icons.location_on_outlined, Colors.orangeAccent, location),

                // ── Contact ─────────────────────────────────────
                if (contact.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildInfoRow(
                      Icons.phone_outlined, Colors.greenAccent, contact),
                ],

                const SizedBox(height: 12),

                // ── Footer: avatar + name + date ────────────────
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: _kSurface,
                      backgroundImage: userPhoto.isNotEmpty
                          ? NetworkImage(userPhoto)
                          : null,
                      child: userPhoto.isEmpty
                          ? Text(
                              postedBy.isNotEmpty
                                  ? postedBy[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        postedBy,
                        style: const TextStyle(
                            color: _kSubText,
                            fontSize: 12,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (dateStr.isNotEmpty)
                      Text(
                        dateStr,
                        style: const TextStyle(
                            color: Colors.white24, fontSize: 11),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: _kSubText, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.find_in_page_outlined, size: 60, color: Colors.white24),
          const SizedBox(height: 14),
          Text(
            _filter == 'All'
                ? "No items reported yet."
                : "No $_filter items found.",
            style: const TextStyle(
                color: _kSubText, fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          const Text(
            "Be the first to report a lost or found item!",
            style: TextStyle(color: Colors.white24, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Post?",
            style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        content: const Text(
          "This will permanently remove this item report.",
          style: TextStyle(color: _kSubText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: _kSubText)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('lost_found')
                  .doc(docId)
                  .delete();
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Delete",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}