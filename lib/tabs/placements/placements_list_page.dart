import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/placement_model.dart';
import 'add_placement_page.dart';

class PlacementsListPage extends StatelessWidget {
  final String userRole;

  // ── Dark theme colors ──────────────────────────────────────
  static const _bg         = Color(0xFF121212);
  static const _surface    = Color(0xFF1A1A1A);
  static const _card       = Color(0xFF1E1E1E);
  static const _accent     = Color(0xFFFFD600);
  static const _textPrimary   = Color(0xFFEEEEEE);
  static const _textSecondary = Color(0xFF9E9E9E);
  static const _divider    = Color(0xFF2A2A2A);

  const PlacementsListPage({super.key, required this.userRole});

  Future<void> _applyToPlacement(BuildContext context, PlacementModel placement) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in first.')));
        return;
      }

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final studentName = userDoc.data()?['name'] ?? 'Unknown Student';

      final appRef = FirebaseFirestore.instance
          .collection('placements')
          .doc(placement.id)
          .collection('applications')
          .doc(user.uid);

      final appSnapshot = await appRef.get();

      if (!appSnapshot.exists) {
        await appRef.set({
          'studentId': user.uid,
          'studentName': studentName,
          'appliedAt': Timestamp.now(),
        });

        await FirebaseFirestore.instance.collection('placements').doc(placement.id).update({
          'applicationCount': FieldValue.increment(1)
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application Recorded Internally!')));
        }
      }

      if (placement.registrationLink != null && placement.registrationLink!.isNotEmpty) {
        final uri = Uri.parse(placement.registrationLink!);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open external link.')));
        }
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  String _getDeadlineText(DateTime deadline) {
    final now = DateTime.now();
    final difference = deadline.difference(now);

    if (difference.isNegative) return "Closed";
    if (difference.inDays == 0) return "Closes Today!";
    if (difference.inDays == 1) return "Closes Tomorrow";
    return "Deadline in ${difference.inDays} Days";
  }

  @override
  Widget build(BuildContext context) {
    bool canPost = userRole.toLowerCase() == 'teacher' || userRole.toLowerCase() == 'admin';

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text("Placement Drives", style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600)),
        backgroundColor: _surface,
        foregroundColor: _textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _divider),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('placements')
            .where('isActive', isEqualTo: true)
            .where('status', isEqualTo: 'Open')
            .orderBy('deadlineDate', descending: false)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: _textSecondary)));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: _accent));

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.business_center, size: 80, color: Colors.grey[700]),
                  const SizedBox(height: 16),
                  const Text("No upcoming placement drives.", style: TextStyle(color: _textSecondary)),
                ],
              ),
            );
          }

          var docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 8),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var placement = PlacementModel.fromMap(docs[index].data() as Map<String, dynamic>, docs[index].id);
              final deadlineStr = _getDeadlineText(placement.deadlineDate.toDate());
              final bool isClosed = placement.deadlineDate.toDate().isBefore(DateTime.now());

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _divider, width: 0.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Company image
                    if (placement.imageUrl != null && placement.imageUrl!.isNotEmpty)
                      Image.network(
                        placement.imageUrl!,
                        height: 140,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          height: 140,
                          color: _surface,
                          child: const Icon(Icons.business, size: 40, color: _textSecondary),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Company name + deadline badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  placement.companyName,
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _textPrimary),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isClosed ? const Color(0xFF2A2A2A) : const Color(0xFF2D1515),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  deadlineStr,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isClosed ? _textSecondary : Colors.red[300],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),
                          Text(
                            placement.jobRole,
                            style: const TextStyle(fontSize: 16, color: _textSecondary, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 12),

                          // Badges
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _badge("${placement.ctc} ${placement.salaryType}", const Color(0xFF1A2D1A), const Color(0xFF4CAF50)),
                              _badge(placement.location, const Color(0xFF1A1E2D), const Color(0xFF64B5F6)),
                              if (placement.eligibleBatch.isNotEmpty)
                                _badge("Batches: ${placement.eligibleBatch.join(', ')}", const Color(0xFF2D2010), const Color(0xFFFFB74D)),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Description
                          Text(
                            placement.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _textSecondary, height: 1.5),
                          ),

                          const SizedBox(height: 12),
                          Divider(color: _divider),

                          // Drive date + Apply button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Drive: ${DateFormat('MMM dd').format(placement.driveDate.toDate())} • ${placement.applicationCount} Applied",
                                style: const TextStyle(fontSize: 12, color: _textSecondary),
                              ),
                              ElevatedButton(
                                onPressed: isClosed ? null : () => _applyToPlacement(context, placement),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isClosed ? const Color(0xFF2A2A2A) : _accent,
                                  disabledBackgroundColor: const Color(0xFF2A2A2A),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                                child: Text(
                                  isClosed ? "Closed" : "Apply Now",
                                  style: TextStyle(
                                    color: isClosed ? _textSecondary : Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: canPost
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (c) => const AddPlacementPage()));
              },
              backgroundColor: _accent,
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text("Post Drive", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  // Helper: dark badge widget
  Widget _badge(String label, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textColor),
      ),
    );
  }
}