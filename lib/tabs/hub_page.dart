import 'package:flutter/material.dart';
import 'notes/departments_page.dart';
import 'events/events_list_page.dart';
import 'placements/placements_list_page.dart';
import 'ai_tools/youtube_summarizer_page.dart';
import 'lost_found/lost_found_page.dart';
import 'ai_tools/connect_ai_page.dart';
import 'digital_id/digital_id_page.dart';
import 'cafeteria/cafeteria_page.dart';
import 'marketplace/marketplace_page.dart';

const _kBg      = Color(0xFF0F0F0F);
const _kCard    = Color(0xFF1C1C1E);
const _kPurple  = Color(0xFF7C4DFF);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);

class HubPage extends StatelessWidget {
  final String userRole;

  const HubPage({super.key, this.userRole = 'Student'});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> items = [
      // ── Digital ID (top) ──────────────────────────────────────────────────
      {
        'icon': Icons.badge_rounded,
        'label': 'Digital ID',
        'sub': 'View your student identity card',
        'colors': [const Color(0xFF0A1A4A), const Color(0xFF1A3A8A)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => const DigitalIdPage())),
      },
      {
        'icon': Icons.menu_book_rounded,
        'label': 'Department Notes',
        'sub': 'Access study materials',
        'colors': [const Color(0xFF1A0533), const Color(0xFF3D1278)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => DepartmentsPage(userRole: userRole))),
      },
      {
        'icon': Icons.calendar_today_rounded,
        'label': 'Events',
        'sub': 'Upcoming campus events',
        'colors': [const Color(0xFF0A1A3A), const Color(0xFF1A3A6A)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => EventsListPage(userRole: userRole))),
      },
      {
        'icon': Icons.search_rounded,
        'label': 'Lost & Found',
        'sub': 'Find or report lost items',
        'colors': [const Color(0xFF1A0A00), const Color(0xFF4A2000)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => LostFoundPage(userRole: userRole))),
      },
      // ── Cafeteria (added after Lost & Found) ──────────────────────────────
      {
        'icon': Icons.restaurant_rounded,
        'label': 'Cafeteria',
        'sub': "Today's menu & prices",
        'colors': [const Color(0xFF1A0800), const Color(0xFF4A1E00)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => CafeteriaPage(userRole: userRole))),
      },
      {
        'icon': Icons.storefront_rounded,
        'label': 'Marketplace',
        'sub': 'Buy & sell on campus',
        'colors': [const Color(0xFF001A10), const Color(0xFF004D2A)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
      builder: (context) => MarketplacePage(userRole: userRole))),
      },
      {
        'icon': Icons.business_center_rounded,
        'label': 'Placements',
        'sub': 'Job & internship listings',
        'colors': [const Color(0xFF1A1200), const Color(0xFF4A3500)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => PlacementsListPage(userRole: userRole))),
      },
      {
        'icon': Icons.smart_display_rounded,
        'label': 'YT Summarizer',
        'sub': 'Summarize any YouTube video',
        'colors': [const Color(0xFF1A0000), const Color(0xFF4A0000)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => const YoutubeSummarizerPage())),
      },
      {
        'icon': Icons.auto_awesome_rounded,
        'label': 'Connect AI',
        'sub': 'Ask anything about campus',
        'colors': [const Color(0xFF0D0D2B), const Color(0xFF1E1B6E)],
        'onTap': () => Navigator.push(context, MaterialPageRoute(
              builder: (context) => const ConnectAIPage())),
      },
    ];

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("Campus Hive",
                style: TextStyle(color: _kText, fontWeight: FontWeight.bold, fontSize: 22)),
            Text("Explore tools and resources",
                style: TextStyle(color: _kSubText, fontSize: 13)),
          ],
        ),
        toolbarHeight: 70,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildCard(
            icon: item['icon'] as IconData,
            label: item['label'] as String,
            sub: item['sub'] as String,
            gradientColors: item['colors'] as List<Color>,
            onTap: item['onTap'] as VoidCallback,
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String label,
    required String sub,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20, top: -20,
              child: Container(
                width: 130, height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04),
                ),
              ),
            ),
            Positioned(
              right: 30, bottom: -30,
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.03),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: Row(
                children: [
                  Container(
                    width: 58, height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 18,
                                fontWeight: FontWeight.bold, letterSpacing: 0.3)),
                        const SizedBox(height: 5),
                        Text(sub,
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.6), fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white, size: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}