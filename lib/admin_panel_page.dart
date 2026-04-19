import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'tabs/user_profile_view.dart';

class AdminPanelPage extends StatefulWidget {
  const AdminPanelPage({super.key});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: const Color(0xFF0D0D0D),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // --- At a Glance ---
            const Text("At a Glance",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildGlanceGrid(),

            const SizedBox(height: 32),

            // --- User Management ---
            const Text("User Management",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildNewUsersChart(),
            const SizedBox(height: 12),
            _buildManageButton(
              icon: Icons.people_outline,
              label: "Manage All Users",
              onTap: () => _showUserManagementSheet(),
            ),

            const SizedBox(height: 32),

            // --- Post Management ---
            const Text("Post Management",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildManageButton(
              icon: Icons.article_outlined,
              label: "Manage All Posts",
              onTap: () => _showPostsSheet(),
            ),

            const SizedBox(height: 32),

            // --- Event Management ---
            const Text("Event Management",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildManageButton(
              icon: Icons.event_outlined,
              label: "Manage All Events",
              onTap: () => _showEventsSheet(),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- AT A GLANCE GRID ---
  Widget _buildGlanceGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGlanceCard(
                label: "Total Users",
                collection: 'users',
                roleFilter: null,
                icon: Icons.people_alt_outlined,
                iconColor: const Color(0xFF5B8DEF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGlanceCard(
                label: "Total Posts",
                collection: 'posts',
                roleFilter: null,
                icon: Icons.list_alt_outlined,
                iconColor: const Color(0xFFFF9800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildGlanceCard(
                label: "Total Events",
                collection: 'events',
                roleFilter: null,
                icon: Icons.event_available_outlined,
                iconColor: const Color(0xFF43A047),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Container()),
          ],
        ),
      ],
    );
  }

  Widget _buildGlanceCard({
    required String label,
    required String collection,
    required String? roleFilter,
    required IconData icon,
    required Color iconColor,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: roleFilter == null
          ? FirebaseFirestore.instance.collection(collection).snapshots()
          : FirebaseFirestore.instance
              .collection(collection)
              .where('role', isEqualTo: roleFilter)
              .snapshots(),
      builder: (context, snapshot) {
        String count = "...";
        if (snapshot.hasData) count = snapshot.data!.docs.length.toString();

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 28),
              const SizedBox(height: 12),
              Text(count,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
        );
      },
    );
  }

  // --- NEW USERS CHART (last 7 days) ---
  Widget _buildNewUsersChart() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        final now = DateTime.now();
        final days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
        final weekLabels = days.map((d) {
          const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          return names[d.weekday - 1];
        }).toList();

        Map<String, int> countPerDay = {for (var d in days) _dateKey(d): 0};
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            if (data['createdAt'] != null) {
              try {
                final dt = data['createdAt'].toDate() as DateTime;
                final key = _dateKey(dt);
                if (countPerDay.containsKey(key)) {
                  countPerDay[key] = countPerDay[key]! + 1;
                }
              } catch (_) {}
            }
          }
        }

        final counts = days.map((d) => countPerDay[_dateKey(d)]!.toDouble()).toList();
        final maxCount = counts.reduce((a, b) => a > b ? a : b);
        final chartMax = maxCount < 1 ? 1.0 : maxCount;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("New Users / 7 Days",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 16),
              SizedBox(
                height: 110,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Y-axis
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(chartMax.toInt().toString(),
                            style: const TextStyle(color: Colors.white38, fontSize: 10)),
                        const Text("0",
                            style: TextStyle(color: Colors.white38, fontSize: 10)),
                      ],
                    ),
                    const SizedBox(width: 8),
                    // Bars
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(7, (i) {
                          final ratio = counts[i] / chartMax;
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 18,
                                height: (80 * ratio) + 2,
                                decoration: BoxDecoration(
                                  color: ratio > 0
                                      ? const Color(0xFF7C4DFF)
                                      : Colors.white12,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(weekLabels[i],
                                  style: const TextStyle(
                                      color: Colors.white38, fontSize: 10)),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _dateKey(DateTime d) => "${d.year}-${d.month}-${d.day}";

  // --- MANAGE BUTTON ---
  Widget _buildManageButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 14),
          ],
        ),
      ),
    );
  }

  // --- USER MANAGEMENT BOTTOM SHEET ---
  void _showUserManagementSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scrollController) => StatefulBuilder(
          builder: (context, setSheetState) => Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setSheetState(() => _searchText = val);
                  },
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search Users...",
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFF7C4DFF), width: 1.5),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance.collection('users').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF7C4DFF), strokeWidth: 2.5),
                      );
                    }
                    var docs = snapshot.data!.docs;
                    var filteredDocs = docs.where((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      String name = data['name'].toString().toLowerCase();
                      return name.contains(_searchText.toLowerCase());
                    }).toList();

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        var data =
                            filteredDocs[index].data() as Map<String, dynamic>;
                        String uid = filteredDocs[index].id;
                        return _buildAdminUserTile(data, uid);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- POSTS BOTTOM SHEET ---
  void _showPostsSheet() {
    final searchController = TextEditingController();
    String searchText = "";

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scrollController) => StatefulBuilder(
          builder: (context, setSheetState) => Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("All Posts",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: searchController,
                  onChanged: (val) => setSheetState(() => searchText = val),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search Posts...",
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF7C4DFF), width: 1.5),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('posts').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF7C4DFF), strokeWidth: 2.5));
                    }
                    var docs = snapshot.data!.docs.where((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      String caption = (data['caption'] ?? '').toString().toLowerCase();
                      return caption.contains(searchText.toLowerCase());
                    }).toList();

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text("No posts found.", style: TextStyle(color: Colors.white38, fontSize: 15)),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        var data = docs[index].data() as Map<String, dynamic>;
                        String docId = docs[index].id;
                        String caption = data['caption'] ?? 'No caption';
                        String author = data['username'] ?? 'Unknown';
                        String mediaType = data['mediaType'] ?? 'image';
                        String mediaUrl = data['mediaUrl'] ?? '';
                        String userPhoto = data['userPhoto'] ?? '';

                        return GestureDetector(
                          onTap: () => _openPostDetail(context, data, docId),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white.withOpacity(0.07)),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF2A2A2A),
                                backgroundImage: userPhoto.isNotEmpty ? NetworkImage(userPhoto) : null,
                                child: userPhoto.isEmpty
                                    ? Text(author.isNotEmpty ? author[0].toUpperCase() : '?',
                                        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))
                                    : null,
                              ),
                              title: Text(caption,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Row(
                                children: [
                                  Icon(
                                    mediaType == 'video' ? Icons.videocam_outlined : Icons.image_outlined,
                                    size: 12, color: Colors.white38,
                                  ),
                                  const SizedBox(width: 4),
                                  Text("$author • $mediaType",
                                      style: const TextStyle(color: Colors.white38, fontSize: 12)),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                onPressed: () async {
                                  await FirebaseFirestore.instance.collection('posts').doc(docId).delete();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Post deleted successfully")),
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- POST DETAIL BOTTOM SHEET ---
  void _openPostDetail(BuildContext context, Map<String, dynamic> data, String docId) {
    String caption = data['caption'] ?? 'No caption';
    String author = data['username'] ?? 'Unknown';
    String userRole = data['userRole'] ?? '';
    String userPhoto = data['userPhoto'] ?? '';
    String mediaType = data['mediaType'] ?? 'image';
    String mediaUrl = data['mediaUrl'] ?? '';
    int likes = (data['likes'] is List) ? (data['likes'] as List).length : 0;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 16),
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                ),
              ),

              // Author row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFF2A2A2A),
                      backgroundImage: userPhoto.isNotEmpty ? NetworkImage(userPhoto) : null,
                      child: userPhoto.isEmpty
                          ? Text(author.isNotEmpty ? author[0].toUpperCase() : '?',
                              style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(author,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                          if (userRole.isNotEmpty)
                            Text(userRole, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        ],
                      ),
                    ),
                    // Delete button
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () async {
                        await FirebaseFirestore.instance.collection('posts').doc(docId).delete();
                        if (mounted) {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Post deleted successfully")),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Media
              if (mediaUrl.isNotEmpty)
                mediaType == 'video'
                    ? Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        height: 220,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withOpacity(0.07)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.play_circle_outline, color: Color(0xFF7C4DFF), size: 56),
                            const SizedBox(height: 10),
                            const Text("Video Post", style: TextStyle(color: Colors.white54, fontSize: 13)),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () async {
                                final Uri uri = Uri.parse(mediaUrl);
                                if (await canLaunchUrl(uri)) await launchUrl(uri);
                              },
                              icon: const Icon(Icons.open_in_new, size: 14, color: Color(0xFF7C4DFF)),
                              label: const Text("Open Video", style: TextStyle(color: Color(0xFF7C4DFF))),
                            ),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: const BorderRadius.all(Radius.zero),
                        child: Image.network(
                          mediaUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 200,
                            color: const Color(0xFF1A1A1A),
                            child: const Center(
                              child: Icon(Icons.broken_image_outlined, color: Colors.white24, size: 48),
                            ),
                          ),
                        ),
                      ),

              const SizedBox(height: 16),

              // Caption
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(caption,
                    style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5)),
              ),

              const SizedBox(height: 16),

              // Likes
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.favorite_outline, color: Colors.redAccent, size: 18),
                    const SizedBox(width: 6),
                    Text("${data['likes'] is List ? (data['likes'] as List).length : 0} Likes",
                        style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- EVENTS BOTTOM SHEET ---
  void _showEventsSheet() {
    final searchController = TextEditingController();
    String searchText = "";

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111111),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scrollController) => StatefulBuilder(
          builder: (context, setSheetState) => Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text("All Events",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: searchController,
                  onChanged: (val) => setSheetState(() => searchText = val),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search Events...",
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF1A1A1A),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF7C4DFF), width: 1.5),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('events').orderBy('createdAt', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF7C4DFF), strokeWidth: 2.5));
                    }
                    var docs = snapshot.data!.docs.where((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      String title = (data['title'] ?? data['name'] ?? '').toString().toLowerCase();
                      return title.contains(searchText.toLowerCase());
                    }).toList();

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text("No events found.", style: TextStyle(color: Colors.white38, fontSize: 15)),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        var data = docs[index].data() as Map<String, dynamic>;
                        String docId = docs[index].id;
                        String title = data['title'] ?? data['name'] ?? 'Untitled';
                        String author = data['userName'] ?? data['organizer'] ?? 'Unknown';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A1A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withOpacity(0.07)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            leading: Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFF43A047).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.event_outlined, color: Color(0xFF43A047), size: 20),
                            ),
                            title: Text(title,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text("By $author",
                                style: const TextStyle(color: Colors.white38, fontSize: 12)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                              onPressed: () async {
                                await FirebaseFirestore.instance.collection('events').doc(docId).delete();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Event deleted successfully")),
                                  );
                                }
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- USER TILE ---
  Widget _buildAdminUserTile(Map<String, dynamic> data, String uid) {
    bool isVerified = data['isVerified'] ?? false;
    String role = data['role'] ?? 'Student';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF2A2A2A),
          backgroundImage: (data['photoUrl'] != null && data['photoUrl'] != "")
              ? NetworkImage(data['photoUrl'])
              : null,
          child: (data['photoUrl'] == null || data['photoUrl'] == "")
              ? Text(data['name'][0],
                  style: const TextStyle(
                      color: Colors.white70, fontWeight: FontWeight.bold))
              : null,
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(data['name'],
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.white),
                  overflow: TextOverflow.ellipsis),
            ),
            if (isVerified)
              const Padding(
                padding: EdgeInsets.only(left: 4.0),
                child: Icon(Icons.verified, color: Color(0xFF1E88E5), size: 16),
              ),
          ],
        ),
        subtitle: Text("$role | ${data['email']}",
            style: const TextStyle(color: Colors.white38, fontSize: 12),
            overflow: TextOverflow.ellipsis),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert, color: Colors.white54),
          color: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (value) =>
              _handleAdminAction(value, uid, data, isVerified),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'verify',
              child: Row(children: [
                Icon(isVerified ? Icons.close : Icons.check,
                    color: isVerified ? Colors.white38 : const Color(0xFF1E88E5),
                    size: 18),
                const SizedBox(width: 10),
                Text(isVerified ? "Remove Verification" : "Verify User",
                    style: const TextStyle(color: Colors.white70)),
              ]),
            ),
            const PopupMenuItem(
              value: 'view',
              child: Row(children: [
                Icon(Icons.visibility, color: Colors.white38, size: 18),
                SizedBox(width: 10),
                Text("View Profile", style: TextStyle(color: Colors.white70)),
              ]),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(children: [
                Icon(Icons.delete, color: Colors.redAccent, size: 18),
                SizedBox(width: 10),
                Text("Delete User", style: TextStyle(color: Colors.redAccent)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAdminAction(
      String action, String uid, Map<String, dynamic> data, bool currentStatus) {
    if (action == 'verify') {
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'isVerified': !currentStatus});
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User Verification Updated")));
    } else if (action == 'delete') {
      _showDeleteConfirmation(uid);
    } else if (action == 'view') {
      Navigator.push(context,
          MaterialPageRoute(builder: (c) => UserProfileView(userId: uid, userData: data)));
    }
  }

  void _showDeleteConfirmation(String uid) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete User?",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
            "This will remove the user from the database. This action cannot be undone.",
            style: TextStyle(color: Colors.white54)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('users').doc(uid).delete();
              if (mounted) Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("User Deleted Successfully")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}