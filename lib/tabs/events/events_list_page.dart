import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/event_model.dart';
import 'add_event_page.dart';

// ── Dark theme colours ───────────────────────────────────────
const _kBg          = Color(0xFF0F0F0F);
const _kCard        = Color(0xFF1A1A1A);
const _kSurface     = Color(0xFF242424);
const _kPurple      = Color(0xFF7C4DFF);
const _kPurpleLight = Color(0xFF9E6FFF);
const _kText        = Color(0xFFEEEEEE);
const _kSubText     = Color(0xFF888888);
const _kBorder      = Color(0xFF2E2E2E);
// ─────────────────────────────────────────────────────────────

class EventsListPage extends StatelessWidget {
  final String userRole;

  const EventsListPage({super.key, required this.userRole});

  @override
  Widget build(BuildContext context) {
    bool isTeacher = userRole.toLowerCase() == 'teacher';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _kBg,
        appBar: AppBar(
          backgroundColor: _kBg,
          elevation: 0,
          iconTheme: const IconThemeData(color: _kText),
          title: const Text(
            "Campus Events",
            style: TextStyle(
                color: _kText, fontWeight: FontWeight.bold, fontSize: 20),
          ),
          bottom: const TabBar(
            labelColor: _kPurpleLight,
            unselectedLabelColor: _kSubText,
            indicatorColor: _kPurple,
            indicatorWeight: 3,
            labelStyle:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: [
              Tab(text: "Upcoming"),
              Tab(text: "Past"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildEventList(isUpcoming: true),
            _buildEventList(isUpcoming: false),
          ],
        ),
        floatingActionButton: isTeacher
            ? FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (c) => const AddEventPage()));
                },
                backgroundColor: _kPurple,
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text("Post Event",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              )
            : null,
      ),
    );
  }

  Widget _buildEventList({required bool isUpcoming}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .where('isActive', isEqualTo: true)
          .where('eventDate',
              isGreaterThanOrEqualTo: isUpcoming ? Timestamp.now() : null)
          .where('eventDate',
              isLessThan: !isUpcoming ? Timestamp.now() : null)
          .orderBy('eventDate', descending: !isUpcoming)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
              child: Text("Error: ${snapshot.error}",
                  style: const TextStyle(color: Colors.redAccent)));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: _kPurple));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 80, color: _kSubText.withOpacity(0.4)),
                const SizedBox(height: 16),
                Text(
                  isUpcoming
                      ? "No upcoming events yet."
                      : "No past events.",
                  style: const TextStyle(color: _kSubText, fontSize: 15),
                ),
              ],
            ),
          );
        }

        var docs = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100, top: 12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var event = EventModel.fromMap(
                docs[index].data() as Map<String, dynamic>,
                docs[index].id);
            return _buildEventCard(context, event, isUpcoming);
          },
        );
      },
    );
  }

  Widget _buildEventCard(
      BuildContext context, EventModel event, bool isUpcoming) {
    final dateStr =
        DateFormat("dd MMM yyyy, hh:mm a").format(event.eventDate.toDate());
    final bool hasImage =
        event.imageUrl != null && event.imageUrl!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Event image ──────────────────────────────────
          if (hasImage)
            Stack(
              children: [
                Image.network(
                  event.imageUrl!,
                  height: 170,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 170,
                    color: _kSurface,
                    child: const Center(
                        child: Icon(Icons.broken_image,
                            size: 50, color: _kSubText)),
                  ),
                ),
                // Gradient fade at bottom of image
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          _kCard.withOpacity(0.9),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              ],
            ),

          // ── Event details ────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  event.title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _kText),
                ),
                const SizedBox(height: 10),

                // Date
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 15, color: _kPurpleLight),
                    const SizedBox(width: 8),
                    Text(dateStr,
                        style: const TextStyle(
                            color: _kSubText,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 6),

                // Venue
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded,
                        size: 15, color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(event.venue,
                          style: const TextStyle(
                              color: _kSubText, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  event.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: _kSubText, fontSize: 13, height: 1.5),
                ),

                const SizedBox(height: 14),
                Divider(color: _kBorder, height: 1),
                const SizedBox(height: 10),

                // Footer row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Posted by
                    Row(
                      children: [
                        const Icon(Icons.person_outline,
                            size: 14, color: _kSubText),
                        const SizedBox(width: 4),
                        Text(
                          event.postedBy,
                          style: const TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: _kSubText),
                        ),
                      ],
                    ),

                    // Register button or Completed badge
                    if (event.isRegistrationRequired && isUpcoming)
                      GestureDetector(
                        onTap: () async {
                          if (event.registrationLink != null &&
                              event.registrationLink!.isNotEmpty) {
                            final uri =
                                Uri.parse(event.registrationLink!);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri,
                                  mode: LaunchMode.externalApplication);
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Could not open link')));
                              }
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: _kPurple.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: _kPurple.withOpacity(0.5)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.open_in_new,
                                  size: 13, color: _kPurpleLight),
                              SizedBox(width: 5),
                              Text("RSVP / Register",
                                  style: TextStyle(
                                      color: _kPurpleLight,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      )
                    else if (!isUpcoming)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: Colors.green.withOpacity(0.4)),
                        ),
                        child: const Text(
                          "Completed",
                          style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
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
  }
}