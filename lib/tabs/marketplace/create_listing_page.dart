import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'listing_model.dart';

const _kBg      = Color(0xFF0F0F0F);
const _kCard    = Color(0xFF1C1C1E);
const _kGreen   = Color(0xFF00C97A);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);

class CreateListingPage extends StatefulWidget {
  final String userRole;
  const CreateListingPage({super.key, this.userRole = 'Student'});

  @override
  State<CreateListingPage> createState() => _CreateListingPageState();
}

class _CreateListingPageState extends State<CreateListingPage> {
  final _formKey      = GlobalKey<FormState>();
  final _titleCtrl    = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _priceCtrl    = TextEditingController();
  final _contactCtrl  = TextEditingController();

  ListingCategory _category = ListingCategory.books;
  bool _loading = false;

  // ── Image state ────────────────────────────────────────────────────────────
  final List<XFile> _pickedImages = [];       // locally picked files
  final int _maxImages = 4;

  // ── Helpers ────────────────────────────────────────────────────────────────
  InputDecoration _inputDecor(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _kSubText),
        prefixIcon: Icon(icon, color: _kSubText, size: 20),
        filled: true,
        fillColor: _kCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _kGreen, width: 1.5),
        ),
      );

  // ── Pick images from gallery ───────────────────────────────────────────────
  Future<void> _pickImages() async {
    final remaining = _maxImages - _pickedImages.length;
    if (remaining <= 0) return;

    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 75);

    if (picked.isEmpty) return;

    setState(() {
      final toAdd = picked.take(remaining).toList();
      _pickedImages.addAll(toAdd);
    });
  }

  // ── Upload all images to Firebase Storage ──────────────────────────────────
  Future<List<String>> _uploadImages(String listingId) async {
    final urls = <String>[];
    for (int i = 0; i < _pickedImages.length; i++) {
      final file = File(_pickedImages[i].path);
      final ref = FirebaseStorage.instance
          .ref()
          .child('marketplace/$listingId/image_$i.jpg');
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      urls.add(url);
    }
    return urls;
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;

      // 1. Create Firestore doc first to get the ID
      final docRef = await FirebaseFirestore.instance
          .collection('marketplace_listings')
          .add({
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': double.parse(_priceCtrl.text.trim()),
        'category': _category.name,
        'sellerName': user.displayName ?? 'Campus User',
        'sellerContact': _contactCtrl.text.trim(),
        'sellerUserId': user.uid,
        'imageUrls': [],
        'createdAt': DateTime.now().toIso8601String(),
        'isAvailable': true,
      });

      // 2. Upload images using docRef.id as folder name
      final imageUrls = await _uploadImages(docRef.id);

      // 3. Update doc with real image URLs
      await docRef.update({'imageUrls': imageUrls});

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: _kText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Post a Listing',
            style: TextStyle(
                color: _kText, fontWeight: FontWeight.bold, fontSize: 20)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [

            // ── Category selector ──────────────────────────────────────────
            const Text('Category',
                style: TextStyle(
                    color: _kSubText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(
              children: ListingCategory.values.map((cat) {
                final labels = {
                  ListingCategory.books:
                      ('Books', Icons.menu_book_rounded),
                  ListingCategory.electronics:
                      ('Electronics', Icons.devices_rounded),
                  ListingCategory.services:
                      ('Services', Icons.miscellaneous_services_rounded),
                };
                final isSelected = _category == cat;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _category = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _kGreen.withOpacity(0.15)
                            : _kCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color:
                                isSelected ? _kGreen : Colors.transparent,
                            width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Icon(labels[cat]!.$2,
                              color: isSelected ? _kGreen : _kSubText,
                              size: 22),
                          const SizedBox(height: 4),
                          Text(labels[cat]!.$1,
                              style: TextStyle(
                                  color:
                                      isSelected ? _kGreen : _kSubText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── Image picker ───────────────────────────────────────────────
            const Text('Photos',
                style: TextStyle(
                    color: _kSubText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  // Existing picked images
                  ..._pickedImages.asMap().entries.map((entry) {
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: FileImage(File(entry.value.path)),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Remove button
                        Positioned(
                          top: 4,
                          right: 14,
                          child: GestureDetector(
                            onTap: () => setState(
                                () => _pickedImages.removeAt(entry.key)),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 14),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),

                  // Add photo button (only if under limit)
                  if (_pickedImages.length < _maxImages)
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: _kCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: _kGreen.withOpacity(0.4),
                              width: 1.5),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_rounded,
                                color: _kGreen.withOpacity(0.7), size: 30),
                            const SizedBox(height: 4),
                            Text(
                              '${_pickedImages.length}/$_maxImages',
                              style: const TextStyle(
                                  color: _kSubText, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Form fields ────────────────────────────────────────────────
            TextFormField(
              controller: _titleCtrl,
              style: const TextStyle(color: _kText),
              decoration: _inputDecor('Title', Icons.title_rounded),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _descCtrl,
              style: const TextStyle(color: _kText),
              decoration:
                  _inputDecor('Description', Icons.description_rounded),
              maxLines: 3,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _priceCtrl,
              style: const TextStyle(color: _kText),
              decoration: _inputDecor(
                  'Price (₹)', Icons.currency_rupee_rounded),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v!.isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Enter valid price';
                return null;
              },
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _contactCtrl,
              style: const TextStyle(color: _kText),
              decoration: _inputDecor(
                  'Phone / Email', Icons.contact_phone_rounded),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 30),

            // ── Submit button ──────────────────────────────────────────────
            GestureDetector(
              onTap: _loading ? null : _submit,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _loading
                        ? [_kCard, _kCard]
                        : [
                            const Color(0xFF001A10),
                            const Color(0xFF004D2A)
                          ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: _loading
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: _kGreen, strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Uploading...',
                                style: TextStyle(
                                    color: _kGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ],
                        )
                      : const Text('Post Listing',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}