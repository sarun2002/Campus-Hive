import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class EditDigitalIdPage extends StatefulWidget {
  const EditDigitalIdPage({super.key});

  @override
  State<EditDigitalIdPage> createState() => _EditDigitalIdPageState();
}

class _EditDigitalIdPageState extends State<EditDigitalIdPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _departmentController = TextEditingController();
  final _courseController = TextEditingController();
  final _yearController = TextEditingController();
  final _validUntilController = TextEditingController();

  String _email = '';
  String _photoUrl = '';
  Uint8List? _pickedImageBytes;
  bool _isLoading = true;
  bool _isSaving = false;

  static const _bg = Color(0xFF0F0F0F);
  static const _text = Color(0xFFEEEEEE);
  static const _subText = Color(0xFF999999);
  static const _accent = Color(0xFF1A3A8A);
  static const _inputBg = Color(0xFF2A2A2E);
  static const _divider = Color(0xFF3A3A3E);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _email = user.email ?? '';
    });

    try {
      final doc = await FirebaseFirestore.instance
          .collection('digital_id')
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        _nameController.text = data['name'] ?? user.displayName ?? '';
        _studentIdController.text = data['studentId'] ?? '';
        _departmentController.text = data['department'] ?? '';
        _courseController.text = data['course'] ?? '';
        _yearController.text = data['year'] ?? '';
        _validUntilController.text = data['validUntil'] ?? '';
        _photoUrl = data['photoUrl'] ?? '';
      } else {
        _nameController.text = user.displayName ?? '';
        _photoUrl = user.photoURL ?? '';
      }
    } catch (_) {}

    setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _pickedImageBytes = bytes);
    }
  }

  Future<String?> _uploadToCloudinary(Uint8List bytes) async {
    try {
      final cloudinary = CloudinaryPublic('dqfwlxis5', 'campus-hive', cache: false);
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(bytes, identifier: 'student_photo', folder: 'digital_id'),
      );
      return response.secureUrl;
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;

      // Upload new photo if picked
      if (_pickedImageBytes != null) {
        final url = await _uploadToCloudinary(_pickedImageBytes!);
        if (url != null) _photoUrl = url;
      }

      await FirebaseFirestore.instance
          .collection('digital_id')
          .doc(user.uid)
          .set({
        'name': _nameController.text.trim(),
        'email': _email,
        'photoUrl': _photoUrl,
        'studentId': _studentIdController.text.trim(),
        'department': _departmentController.text.trim(),
        'course': _courseController.text.trim(),
        'year': _yearController.text.trim(),
        'validUntil': _validUntilController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Digital ID saved successfully! ✅'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isSaving = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
    _departmentController.dispose();
    _courseController.dispose();
    _yearController.dispose();
    _validUntilController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: _text,
        title: const Text('Edit Digital ID',
            style: TextStyle(color: _text, fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Photo Picker ──
                    Center(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: 100, height: 120,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFF1A237E), width: 2),
                                color: const Color(0xFF2A2A2E),
                              ),
                              child: _pickedImageBytes != null
                                  ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
                                  : _photoUrl.isNotEmpty
                                      ? Image.network(_photoUrl, fit: BoxFit.cover)
                                      : Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: const [
                                            Icon(Icons.person, size: 44, color: Color(0xFF9E9E9E)),
                                            SizedBox(height: 6),
                                            Text('Tap to add',
                                                style: TextStyle(color: Color(0xFF999999), fontSize: 11)),
                                          ],
                                        ),
                            ),
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF1A237E),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    const Center(
                      child: Text('Tap photo to change',
                          style: TextStyle(color: Color(0xFF999999), fontSize: 12)),
                    ),

                    const SizedBox(height: 24),

                    _sectionLabel('STUDENT DETAILS'),
                    const SizedBox(height: 12),

                    _buildField(
                      controller: _nameController,
                      label: 'Full Name',
                      hint: 'e.g. Sarun Soman',
                      icon: Icons.person_outlined,
                      validator: (v) => v!.isEmpty ? 'Please enter your name' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildField(
                      controller: _studentIdController,
                      label: 'Student ID',
                      hint: 'e.g. MGP24MCA2055',
                      icon: Icons.badge_outlined,
                      validator: (v) => v!.isEmpty ? 'Please enter your student ID' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildField(
                      controller: _departmentController,
                      label: 'Department',
                      hint: 'e.g. Computer Application',
                      icon: Icons.account_balance_outlined,
                      validator: (v) => v!.isEmpty ? 'Please enter your department' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildField(
                      controller: _courseController,
                      label: 'Course',
                      hint: 'e.g. MCA',
                      icon: Icons.school_outlined,
                      validator: (v) => v!.isEmpty ? 'Please enter your course' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildField(
                      controller: _yearController,
                      label: 'Year / Semester',
                      hint: 'e.g. S4',
                      icon: Icons.calendar_today_outlined,
                      validator: (v) => v!.isEmpty ? 'Please enter your year' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildField(
                      controller: _validUntilController,
                      label: 'Valid Until',
                      hint: 'e.g. May 2026',
                      icon: Icons.event_outlined,
                      validator: (v) => v!.isEmpty ? 'Please enter validity date' : null,
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A3A8A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 22, height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('Save Digital ID',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionLabel(String label) => Text(label,
      style: const TextStyle(
          color: _subText, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5));

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: const TextStyle(color: _text, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: _subText, fontSize: 13),
        hintStyle: TextStyle(color: _subText.withOpacity(0.5), fontSize: 13),
        prefixIcon: Icon(icon, color: _subText, size: 20),
        filled: true,
        fillColor: _inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _divider)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _divider)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A3A8A), width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red)),
      ),
    );
  }
}