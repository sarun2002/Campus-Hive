import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  Future<void> _acceptRequest(
      BuildContext context, String senderId, String senderName) async {
    final currentUser = FirebaseAuth.instance.currentUser!;

    // 1. Add sender to MY connections
    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('connections')
        .doc(senderId)
        .set({'timestamp': Timestamp.now()});

    // 2. Add ME to sender's connections
    await FirebaseFirestore.instance
        .collection('users')
        .doc(senderId)
        .collection('connections')
        .doc(currentUser.uid)
        .set({'timestamp': Timestamp.now()});

    // 3. Delete the request
    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('requests')
        .doc(senderId)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("You are now connected with $senderName!"),
        backgroundColor: const Color(0xFF1E1E1E),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // ✅ dark background
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF1A1A1A), // ✅ dark appbar
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white), // ✅ white back arrow
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('requests')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFD600)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined,
                      size: 60, color: Colors.grey[700]),
                  const SizedBox(height: 10),
                  const Text(
                    "No new notifications",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var req = snapshot.data!.docs[index];
              var data = req.data() as Map<String, dynamic>;

              return Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E), // ✅ dark card
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey[800],
                    backgroundImage: (data['photoUrl'] ?? '').isNotEmpty
                        ? NetworkImage(data['photoUrl'])
                        : null,
                    child: (data['photoUrl'] ?? '').isEmpty
                        ? Text(
                            (data['name'] ?? 'U')[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          )
                        : null,
                  ),
                  title: Text(
                    "${data['name']} wants to connect",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    data['role'] ?? '',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  trailing: SizedBox(
                    width: 140,
                    child: Row(
                      children: [
                        // Accept Button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _acceptRequest(
                                context, data['uid'], data['name']),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD600),
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 35),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Accept",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        // Ignore Button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await req.reference.delete();
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 35),
                              side: BorderSide(color: Colors.grey[700]!),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              "Ignore",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}