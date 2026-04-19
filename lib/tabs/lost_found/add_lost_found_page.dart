import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/cloudinary_service.dart';

const _kBg      = Color(0xFF0D0D0D);
const _kCard    = Color(0xFF1A1A1A);
const _kSurface = Color(0xFF242424);
const _kPurple  = Color(0xFF7C4DFF);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF888888);

class AddLostFoundPage extends StatefulWidget {
  const AddLostFoundPage({super.key});

  @override
  State<AddLostFoundPage> createState() => _AddLostFoundPageState();
}

class _AddLostFoundPageState extends State<AddLostFoundPage> {
  final _titleController    = TextEditingController();
  final _descController     = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController  = TextEditingController();

  final _cloudinaryService  = CloudinaryService();
  final _picker             = ImagePicker();

  File? _selectedImage;
  String _type = 'Lost';
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a title!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      String? imageUrl;

      if (_selectedImage != null) {
        imageUrl = await _cloudinaryService.uploadImage(
          XFile(_selectedImage!.path),
        );
      }

      final user = FirebaseAuth.instance.currentUser!;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data() ?? {};

      String postedBy  = userData['name'] ?? 'Unknown';
      String userPhoto = userData['photoUrl'] ?? '';

      await FirebaseFirestore.instance.collection('lost_found').add({
        'uid': user.uid,
        'postedBy': postedBy,
        'userPhoto': userPhoto,
        'type': _type,
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'location': _locationController.text.trim(),
        'contact': _contactController.text.trim(),
        'imageUrl': imageUrl ?? '',
        'date': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Item reported successfully!"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );

    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: _kBg,

      appBar: AppBar(
        title: const Text(
          "Report Item",
          style: TextStyle(
            color: _kText,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),

        backgroundColor: _kBg,
        foregroundColor: _kText,
        elevation: 0,

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),

            child: TextButton(
              onPressed: _isUploading ? null : _submit,

              style: TextButton.styleFrom(
                backgroundColor: _kPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),

              child: _isUploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      "SUBMIT",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(child: _buildTypeButton('Lost', Colors.redAccent)),
                const SizedBox(width: 10),
                Expanded(child: _buildTypeButton('Found', Colors.green)),
              ],
            ),

            const SizedBox(height: 20),

            GestureDetector(
              onTap: _pickImage,

              child: Container(
                height: _selectedImage != null ? 220 : 120,
                width: double.infinity,

                decoration: BoxDecoration(
                  color: _kCard,
                  borderRadius: BorderRadius.circular(14),

                  image: _selectedImage != null
                      ? DecorationImage(
                          image: FileImage(_selectedImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),

                child: _selectedImage == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            color: _kSubText,
                            size: 36,
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Tap to add photo",
                            style: TextStyle(color: _kSubText),
                          )
                        ],
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 20),

            _buildTextField(
              _titleController,
              "Title",
              Icons.title,
            ),

            const SizedBox(height: 12),

            _buildTextField(
              _descController,
              "Description",
              Icons.description,
              maxLines: 4,
            ),

            const SizedBox(height: 12),

            _buildTextField(
              _locationController,
              "Location",
              Icons.location_on,
            ),

            const SizedBox(height: 12),

            _buildTextField(
              _contactController,
              "Contact Info",
              Icons.phone,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed: _isUploading ? null : _submit,

                style: ElevatedButton.styleFrom(
                  backgroundColor: _kPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Submit Report",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton(String label, Color color) {

    bool selected = _type == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _type = label;
        });
      },

      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),

        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : _kCard,
          borderRadius: BorderRadius.circular(12),
        ),

        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? color : _kSubText,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    int maxLines = 1,
  }) {

    return TextField(
      controller: controller,
      maxLines: maxLines,

      style: const TextStyle(color: _kText),

      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _kSubText),

        prefixIcon: Icon(icon, color: _kSubText),

        filled: true,
        fillColor: _kCard,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}