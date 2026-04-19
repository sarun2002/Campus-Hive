import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import 'edit_digital_id_page.dart';

// ─── Student Model ────────────────────────────────────────────────────────────
class StudentModel {
  final String name;
  final String studentId;
  final String department;
  final String course;
  final String year;
  final String email;
  final String photoUrl;
  final String validUntil;

  const StudentModel({
    required this.name,
    required this.studentId,
    required this.department,
    required this.course,
    required this.year,
    required this.email,
    required this.photoUrl,
    required this.validUntil,
  });

  factory StudentModel.fromFirestore(Map<String, dynamic> data) {
    return StudentModel(
      name: data['name'] ?? '',
      studentId: data['studentId'] ?? '',
      department: data['department'] ?? '',
      course: data['course'] ?? '',
      year: data['year'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      validUntil: data['validUntil'] ?? '',
    );
  }
}

// ─── Digital ID Page ──────────────────────────────────────────────────────────
class DigitalIdPage extends StatefulWidget {
  const DigitalIdPage({super.key});

  @override
  State<DigitalIdPage> createState() => _DigitalIdPageState();
}

class _DigitalIdPageState extends State<DigitalIdPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isFront = true;

  StudentModel? _student;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _fetchStudentData();
  }

  Future<void> _fetchStudentData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        setState(() { _error = 'User not logged in.'; _isLoading = false; });
        return;
      }
      final doc = await FirebaseFirestore.instance
          .collection('digital_id').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        setState(() {
          _student = StudentModel.fromFirestore(doc.data()!);
          _isLoading = false;
        });
      } else {
        final user = FirebaseAuth.instance.currentUser!;
        final newStudent = {
          'name': user.displayName ?? 'Student',
          'studentId': 'CH-${uid.substring(0, 8).toUpperCase()}',
          'department': '', 'course': '', 'year': '',
          'email': user.email ?? '',
          'photoUrl': user.photoURL ?? '',
          'validUntil': 'May 2026',
        };
        await FirebaseFirestore.instance
            .collection('digital_id').doc(uid).set(newStudent);
        setState(() {
          _student = StudentModel.fromFirestore(newStudent);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() { _error = 'Failed to load ID: ${e.toString()}'; _isLoading = false; });
    }
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  void _flipCard() {
    if (_isFront) { _controller.forward(); } else { _controller.reverse(); }
    setState(() => _isFront = !_isFront);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        title: const Text('Digital ID',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1C1C1E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Digital ID',
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EditDigitalIdPage()));
              setState(() => _isLoading = true);
              _fetchStudentData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red))))
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: _flipCard,
                        child: AnimatedBuilder(
                          animation: _animation,
                          builder: (context, child) {
                            final angle = _animation.value * math.pi;
                            final isFrontVisible = angle < math.pi / 2;
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateY(angle),
                              child: isFrontVisible
                                  ? _FrontCard(student: _student!)
                                  : Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()..rotateY(math.pi),
                                      child: _BackCard(student: _student!),
                                    ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.touch_app_outlined, size: 18, color: Color(0xFF999999)),
                          SizedBox(width: 6),
                          Text('Tap card to flip',
                              style: TextStyle(color: Color(0xFF999999), fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A2A1A),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.verified, color: Color(0xFF2E7D32), size: 18),
                            SizedBox(width: 8),
                            Text('Verified Student',
                                style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

// ─── Front Card (College ID style) ───────────────────────────────────────────
class _FrontCard extends StatelessWidget {
  final StudentModel student;
  const _FrontCard({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Top red bar ──
          Container(
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFCC0000),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
          ),

          // ── College Logo & Name ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              children: [
                // Logo circle
                Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFCC0000), width: 2),
                    color: Colors.white,
                  ),
                  child: const Icon(Icons.school, color: Color(0xFFCC0000), size: 28),
                ),
                const SizedBox(height: 8),
                const Text(
                  'CAMPUS HIVE',
                  style: TextStyle(
                    color: Color(0xFF1A237E),
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'LEARN · GROW · EXCEL',
                  style: TextStyle(
                    color: Color(0xFF888888),
                    fontSize: 8,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Container(height: 1, color: const Color(0xFFCC0000)),
                const SizedBox(height: 2),
                Container(height: 2.5, color: const Color(0xFF1A237E)),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Student Photo ──
          Container(
            width: 90, height: 110,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF1A237E), width: 2),
              color: const Color(0xFFEEEEEE),
            ),
            child: student.photoUrl.isNotEmpty
                ? Image.network(student.photoUrl, fit: BoxFit.cover)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person, size: 44, color: Color(0xFF9E9E9E)),
                      Text(
                        student.name.isNotEmpty ? student.name[0] : 'S',
                        style: const TextStyle(
                          color: Color(0xFF1A237E),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 14),

          // ── Student Info ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text(
                  student.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF1A237E),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  student.studentId,
                  style: const TextStyle(
                    color: Color(0xFF333333),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  student.course,
                  style: const TextStyle(
                    color: Color(0xFF555555),
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  student.department,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF777777),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // ── Bottom red bar ──
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1A237E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Center(
              child: Text(
                'Valid Until: ${student.validUntil}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Back Card ────────────────────────────────────────────────────────────────
class _BackCard extends StatelessWidget {
  final StudentModel student;
  const _BackCard({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Top bar ──
          Container(
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFCC0000),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'CAMPUS HIVE',
            style: TextStyle(
              color: Color(0xFF1A237E),
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(height: 2, color: const Color(0xFFCC0000)),
          ),

          const SizedBox(height: 16),

          // ── QR Code ──
          QrImageView(
            data: '${student.studentId}|${student.name}|${student.email}',
            version: QrVersions.auto,
            size: 150,
            backgroundColor: Colors.white,
          ),

          const SizedBox(height: 12),

          const Text(
            'Scan to verify identity',
            style: TextStyle(color: Color(0xFF888888), fontSize: 11),
          ),

          const SizedBox(height: 16),

          // ── Info rows ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _infoRow(Icons.badge_outlined, student.studentId),
                const SizedBox(height: 8),
                _infoRow(Icons.school_outlined, student.year),
                const SizedBox(height: 8),
                _infoRow(Icons.email_outlined, student.email),
              ],
            ),
          ),

          const Spacer(),

          // ── Bottom bar ──
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1A237E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: const Center(
              child: Text(
                'If found, please return to campus',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF1A237E)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF424242),
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}