import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'connections_list_page.dart'; // To view their connections if allowed

class UserProfileView extends StatefulWidget {
  final String userId; // The ID of the person we are viewing
  final Map<String, dynamic> userData; // Initial data passed from search

  const UserProfileView({super.key, required this.userId, required this.userData});

  @override
  State<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<UserProfileView> {
  final currentUser = FirebaseAuth.instance.currentUser!;
  String connectionStatus = "Connect"; // States: Connect, Pending, Connected

  @override
  void initState() {
    super.initState();
    _checkConnectionStatus();
  }

  // Check connection status logic
  Future<void> _checkConnectionStatus() async {
    // 1. Check if already connected
    var connectionDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('connections')
        .doc(widget.userId)
        .get();

    if (connectionDoc.exists) {
      if (mounted) setState(() => connectionStatus = "Connected");
      return;
    }

    // 2. Check if I already sent a request
    var requestDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('requests')
        .doc(currentUser.uid)
        .get();

    if (requestDoc.exists) {
      if (mounted) setState(() => connectionStatus = "Pending");
    }
  }

  Future<void> _sendConnectionRequest() async {
    setState(() => connectionStatus = "Pending");

    // Fetch MY details to send to them
    var myDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
    var myData = myDoc.data() as Map<String, dynamic>;

    // Add to THEIR requests sub-collection
    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection('requests')
        .doc(currentUser.uid)
        .set({
      'uid': currentUser.uid,
      'name': myData['name'],
      'photoUrl': myData['photoUrl'] ?? "",
      'role': myData['role'] ?? "Student",
      'timestamp': Timestamp.now(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Connection request sent!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(widget.userData['name'], style: const TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
          elevation: 0,
        ),
        body: StreamBuilder<DocumentSnapshot>(
          // Fetch THIS user's live profile data
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(widget.userId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            
            // Merge live data with initial data
            var liveData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
            var displayData = {...widget.userData, ...liveData}; // Live data overrides initial

            // Extract Safe Variables
            String name = displayData['name'] ?? "User";
            String email = displayData['email'] ?? "";
            String role = displayData['role'] ?? "Student";
            String bio = displayData['bio'] ?? "No bio available.";
            String dept = displayData['department'] ?? "General";
            String photoUrl = displayData['photoUrl'] ?? "";
            int postCount = displayData['postCount'] ?? 0;
            String username = displayData['username'] ?? "@${email.split('@')[0]}";
            bool isVerified = displayData['isVerified'] ?? false;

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
                            
                            // --- Top Row: Photo & Stats ---
                            Row(
                              children: [
                                // Profile Image
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey[200],
                                    border: Border.all(color: Colors.deepPurple, width: 2),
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
                                            name.isNotEmpty ? name[0].toUpperCase() : "U",
                                            style: const TextStyle(
                                                fontSize: 40, 
                                                fontWeight: FontWeight.bold, 
                                                color: Colors.deepPurple),
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 20),
                                
                                // Stats
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      
                                      // --- LIVE COUNT FOR CONNECTIONS ---
                                      StreamBuilder<QuerySnapshot>(
                                        stream: FirebaseFirestore.instance
                                            .collection('users')
                                            .doc(widget.userId)
                                            .collection('connections')
                                            .snapshots(),
                                        builder: (context, connSnapshot) {
                                          String count = "0";
                                          if (connSnapshot.hasData) {
                                            count = connSnapshot.data!.docs.length.toString();
                                          }
                                          
                                          return _buildStatItem("Connects", count, () {
                                            if (connectionStatus == "Connected") {
                                              Navigator.push(context, MaterialPageRoute(builder: (c) => ConnectionsListPage(userId: widget.userId)));
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connect to view their connections!")));
                                            }
                                          });
                                        },
                                      ),

                                      _buildStatItem("Posts", postCount.toString(), null),
                                      _buildStatItem("Videos", "0", null),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),

                            // --- Name & Role ---
                            Row(
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                                if (isVerified)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 6.0),
                                    child: Icon(Icons.verified, color: Colors.blue, size: 20),
                                  ),
                              ],
                            ),
                            Text(
                              username,
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                            
                            const SizedBox(height: 8),

                            // --- Badges ---
                            Row(
                              children: [
                                _buildBadge(role, role == 'Teacher' ? Colors.orange : Colors.deepPurple),
                                const SizedBox(width: 8),
                                _buildBadge(dept, Colors.blueGrey),
                              ],
                            ),
                            
                            const SizedBox(height: 12),
                            
                            // --- Bio ---
                            Text(
                              bio,
                              style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87),
                            ),

                            const SizedBox(height: 20),

                            // --- ACTION BUTTON (Connect / Pending) ---
                            SizedBox(
                              width: double.infinity,
                              height: 45,
                              child: ElevatedButton(
                                onPressed: connectionStatus == "Connect" ? _sendConnectionRequest : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: connectionStatus == "Connected" 
                                      ? Colors.green 
                                      : (connectionStatus == "Pending" ? Colors.grey : Colors.deepPurple),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  connectionStatus == "Pending" ? "Request Sent" : connectionStatus,
                                  style: const TextStyle(
                                    color: Colors.white, 
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16
                                  )
                                ),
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
                  const TabBar(
                    labelColor: Colors.deepPurple,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.deepPurple,
                    labelStyle: TextStyle(fontWeight: FontWeight.bold),
                    tabs: [
                      Tab(text: "All Posts"),
                      Tab(text: "Photos"),
                      Tab(text: "Videos"),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildEmptyState("No posts shared yet"),
                        _buildEmptyState("No photos uploaded"),
                        _buildEmptyState("No videos available"),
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

  // --- Helper Widgets ---

  Widget _buildStatItem(String label, String count, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color, 
          fontWeight: FontWeight.bold,
          fontSize: 12
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.grid_off_rounded, size: 50, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text(message, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }
}