import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../services/cloudinary_service.dart';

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

class AddEventPage extends StatefulWidget {
  const AddEventPage({super.key});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController        = TextEditingController();
  final _descriptionController  = TextEditingController();
  final _venueController        = TextEditingController();
  final _registrationLinkController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  XFile?    _selectedImage;
  bool _isRegistrationRequired = false;
  bool _isUploading            = false;

  // ── unchanged logic ─────────────────────────────────────────
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

  Future<void> _pickDateTime() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 0),
      );
      if (time != null) {
        setState(() {
          _selectedDate = date;
          _selectedTime = time;
        });
      }
    }
  }

  Future<void> _uploadEvent() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select Event Date & Time')));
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
      final teacherName = userDoc.data()?['name'] ?? 'Unknown Teacher';

      final eventDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      String? imageUrl;
      if (_selectedImage != null) {
        final cloudinary = CloudinaryService();
        imageUrl = await cloudinary.uploadImage(_selectedImage!);
      }

      final eventRef =
          FirebaseFirestore.instance.collection('events').doc();
      await eventRef.set({
        'title':       _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'venue':       _venueController.text.trim(),
        'eventDate':   Timestamp.fromDate(eventDateTime),
        'imageUrl':    imageUrl,
        'isRegistrationRequired': _isRegistrationRequired,
        'registrationLink': _isRegistrationRequired
            ? _registrationLinkController.text.trim()
            : null,
        'postedBy':  teacherName,
        'teacherId': user.uid,
        'isActive':  true,
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event Added Successfully!')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }
  // ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final dateTimeStr =
        _selectedDate != null && _selectedTime != null
            ? DateFormat('dd MMM yyyy, hh:mm a').format(DateTime(
                _selectedDate!.year,
                _selectedDate!.month,
                _selectedDate!.day,
                _selectedTime!.hour,
                _selectedTime!.minute))
            : "Select Date & Time";

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: _kText),
        title: const Text(
          "Create Event",
          style: TextStyle(
              color: _kText, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // ── Event Poster picker ──────────────────────────
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: _kCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _kBorder),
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
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: _kPurple.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add_photo_alternate,
                                  size: 36, color: _kPurpleLight),
                            ),
                            const SizedBox(height: 10),
                            const Text("Add Event Poster (Optional)",
                                style: TextStyle(
                                    color: _kSubText, fontSize: 14)),
                          ],
                        )
                      : Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              child: const Text("Change",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Event Title ──────────────────────────────────
              _buildLabel("Event Title"),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _titleController,
                hint: "e.g. Tech Fest 2025",
                validator: (val) => val!.isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 18),

              // ── Venue ────────────────────────────────────────
              _buildLabel("Venue / Location"),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _venueController,
                hint: "e.g. Main Auditorium",
                validator: (val) => val!.isEmpty ? 'Enter a venue' : null,
              ),
              const SizedBox(height: 18),

              // ── Date & Time ──────────────────────────────────
              _buildLabel("Date & Time"),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDateTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _kBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: _kPurpleLight, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        dateTimeStr,
                        style: TextStyle(
                          color: _selectedDate != null
                              ? _kText
                              : _kSubText,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // ── Description ──────────────────────────────────
              _buildLabel("Description"),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _descriptionController,
                hint: "Describe the event...",
                maxLines: 4,
                validator: (val) =>
                    val!.isEmpty ? 'Enter a description' : null,
              ),
              const SizedBox(height: 18),

              // ── Registration toggle ──────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: _kCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _kBorder),
                ),
                child: SwitchListTile(
                  title: const Text("Registration Required",
                      style: TextStyle(color: _kText, fontSize: 15)),
                  activeColor: _kPurpleLight,
                  value: _isRegistrationRequired,
                  onChanged: (val) =>
                      setState(() => _isRegistrationRequired = val),
                ),
              ),

              if (_isRegistrationRequired) ...[
                const SizedBox(height: 14),
                _buildLabel("Registration Link"),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _registrationLinkController,
                  hint: "https://forms.google.com/...",
                  validator: (val) =>
                      val!.isEmpty ? 'Enter a registration link' : null,
                ),
              ],

              const SizedBox(height: 32),

              // ── Publish button ───────────────────────────────
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _uploadEvent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPurple,
                    disabledBackgroundColor: _kPurple.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isUploading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          "Publish Event",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Reusable dark label ──────────────────────────────────────
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
          color: _kSubText, fontSize: 13, fontWeight: FontWeight.w600),
    );
  }

  // ── Reusable dark text field ─────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: _kText, fontSize: 15),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _kSubText, fontSize: 14),
        filled: true,
        fillColor: _kSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _kPurple, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}