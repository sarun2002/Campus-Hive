import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../services/cloudinary_service.dart';

class AddPlacementPage extends StatefulWidget {
  const AddPlacementPage({super.key});

  @override
  State<AddPlacementPage> createState() => _AddPlacementPageState();
}

class _AddPlacementPageState extends State<AddPlacementPage> {
  // ── Dark theme colors ──────────────────────────────────────
  static const _bg = Color(0xFF121212);
  static const _surface = Color(0xFF1A1A1A);
  static const _card = Color(0xFF1E1E1E);
  static const _divider = Color(0xFF2A2A2A);
  static const _accent = Color(0xFFFFD600);
  static const _textPrimary = Color(0xFFEEEEEE);
  static const _textSecondary = Color(0xFF9E9E9E);

  final _formKey = GlobalKey<FormState>();

  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _ctcController = TextEditingController();
  final _locationController = TextEditingController();
  final _departmentsController = TextEditingController();
  final _batchController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();

  String _salaryType = 'LPA';
  DateTime? _driveDate;
  DateTime? _deadlineDate;
  XFile? _selectedImage;
  bool _isUploading = false;

  final List<String> _salaryTypes = ['LPA', 'Monthly', 'Stipend'];

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _pickDate({required bool isDrive}) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFFFD600),
            onPrimary: Colors.black,
            surface: Color(0xFF1E1E1E),
            onSurface: Color(0xFFEEEEEE),
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() {
        if (isDrive) {
          _driveDate = date;
        } else {
          _deadlineDate = date;
        }
      });
    }
  }

  bool _isValidUrl(String url) {
    return Uri.tryParse(url)?.hasAbsolutePath ?? false;
  }

  Future<void> _uploadPlacement() async {
    if (!_formKey.currentState!.validate()) return;

    if (_driveDate == null || _deadlineDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both Drive Date and Deadline'),
        ),
      );
      return;
    }

    if (_deadlineDate!.isAfter(_driveDate!) ||
        _deadlineDate!.isAtSameMomentAs(_driveDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deadline must be strictly before the Drive Date'),
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Not authenticated");

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final teacherName = userDoc.data()?['name'] ?? 'Unknown Admin/Teacher';

      String? imageUrl;
      if (_selectedImage != null) {
        final cloudinary = CloudinaryService();
        imageUrl = await cloudinary.uploadImage(_selectedImage!);
      }

      List<String> depts = _departmentsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      List<String> batches = _batchController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final placementRef = FirebaseFirestore.instance
          .collection('placements')
          .doc();
      await placementRef.set({
        'companyName': _companyController.text.trim(),
        'jobRole': _roleController.text.trim(),
        'description': _descController.text.trim(),
        'ctc': _ctcController.text.trim(),
        'salaryType': _salaryType,
        'location': _locationController.text.trim(),
        'eligibleDepartments': depts,
        'eligibleBatch': batches,
        'driveDate': Timestamp.fromDate(_driveDate!),
        'deadlineDate': Timestamp.fromDate(_deadlineDate!),
        'registrationLink': _linkController.text.trim().isNotEmpty
            ? _linkController.text.trim()
            : null,
        'imageUrl': imageUrl,
        'applicationCount': 0,
        'status': "Open",
        'postedBy': teacherName,
        'teacherId': user.uid,
        'isActive': true,
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Placement Drive Added Successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // ── Reusable dark input decoration ──
  InputDecoration _inputDecor(String label, {String? hint, Widget? prefix}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: _textSecondary),
      hintStyle: const TextStyle(color: _textSecondary),
      prefixIcon: prefix,
      filled: true,
      fillColor: _surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text(
          "Post Placement Drive",
          style: TextStyle(color: _textPrimary, fontWeight: FontWeight.w600),
        ),
        backgroundColor: _surface,
        foregroundColor: _textPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _divider),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _divider, width: 0.5),
                    image: _selectedImage != null
                        ? DecorationImage(
                            image: FileImage(File(_selectedImage!.path)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.business,
                              size: 50,
                              color: _textSecondary,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Company Logo/Poster (Optional)",
                              style: TextStyle(color: _textSecondary),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 16),

              // Company Name
              TextFormField(
                controller: _companyController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor('Company Name'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Job Role
              TextFormField(
                controller: _roleController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor('Job Role (e.g. SDE 1, Analyst)'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // CTC + Salary Type
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _ctcController,
                      style: const TextStyle(color: _textPrimary),
                      decoration: _inputDecor('Salary/CTC (e.g. 10 - 15)'),
                      validator: (val) => val!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      value: _salaryType,
                      dropdownColor: _card,
                      style: const TextStyle(color: _textPrimary),
                      decoration: _inputDecor('Type'),
                      items: _salaryTypes
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(
                                type,
                                style: const TextStyle(color: _textPrimary),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _salaryType = val!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Location
              TextFormField(
                controller: _locationController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor(
                  'Location / Mode (e.g. Remote, On-Campus, Bangalore)',
                ),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Departments
              TextFormField(
                controller: _departmentsController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor(
                  'Eligible Departments (Comma separated)',
                  hint: 'MCA, BTech CS, MTech',
                ),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Batches
              TextFormField(
                controller: _batchController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor(
                  'Eligible Batches (Comma separated)',
                  hint: '2025, 2026',
                ),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Date pickers
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isDrive: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textPrimary,
                        side: const BorderSide(color: _divider),
                        backgroundColor: _surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(
                        Icons.timer_off_outlined,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      label: Text(
                        _deadlineDate == null
                            ? 'Deadline'
                            : DateFormat('dd MMM yyyy').format(_deadlineDate!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isDrive: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _textPrimary,
                        side: const BorderSide(color: _divider),
                        backgroundColor: _surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(
                        Icons.event,
                        color: Colors.blueAccent,
                        size: 18,
                      ),
                      label: Text(
                        _driveDate == null
                            ? 'Drive Date'
                            : DateFormat('dd MMM yyyy').format(_driveDate!),
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Registration Link
              TextFormField(
                controller: _linkController,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor(
                  'External Registration Link (Optional)',
                  hint: 'https://...',
                ),
                validator: (val) {
                  if (val != null && val.isNotEmpty && !_isValidUrl(val)) {
                    return 'Enter a valid URL starting with http/https';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descController,
                maxLines: 4,
                style: const TextStyle(color: _textPrimary),
                decoration: _inputDecor('Detailed Description'),
                validator: (val) => val!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _uploadPlacement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    disabledBackgroundColor: const Color(0xFF2A2A2A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: _isUploading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text(
                          "Post Placement Drive",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
