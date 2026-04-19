import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddNotePage extends StatefulWidget {
  final String userRole;
  const AddNotePage({super.key, required this.userRole});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _semController = TextEditingController();
  
  PlatformFile? _pickedFile;
  bool _isUploading = false;
  String _selectedDept = 'Computer Science';

  // Function to pick a PDF/Document
  Future<void> _selectFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'ppt'],
    );

    if (result != null) {
      setState(() {
        _pickedFile = result.files.first;
      });
    }
  }

  // Function to Upload to Firebase
  Future<void> _uploadNote() async {
    if (_titleController.text.isEmpty || _pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please add a title and select a file")),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      // 1. Upload File to Firebase Storage
      final file = File(_pickedFile!.path!);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${_pickedFile!.name}';
      final storageRef = FirebaseStorage.instance.ref().child('notes/$fileName');
      
      UploadTask uploadTask = storageRef.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      // 2. Save Metadata to Firestore
      await FirebaseFirestore.instance.collection('notes').add({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'department': _selectedDept,
        'semester': _semController.text.trim(),
        'fileUrl': downloadUrl,
        'fileName': _pickedFile!.name,
        'authorId': FirebaseAuth.instance.currentUser?.uid,
        'authorName': FirebaseAuth.instance.currentUser?.displayName ?? "Teacher",
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Note Uploaded Successfully!"), backgroundColor: Colors.green),
        );
        // Clear form
        _titleController.clear();
        _descController.clear();
        _semController.clear();
        setState(() {
          _pickedFile = null;
          _isUploading = false;
        });
      }
    } catch (e) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isTeacher = widget.userRole.toLowerCase() == 'teacher';

    return Scaffold(
      appBar: AppBar(title: Text(isTeacher ? "Upload Notes" : "New Post")),
      body: _isUploading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Note Title")),
                const SizedBox(height: 15),
                
                if (isTeacher) ...[
                  DropdownButtonFormField<String>(
                    value: _selectedDept,
                    items: ['Computer Science', 'Mechanical', 'Civil', 'Electrical']
                        .map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) => setState(() => _selectedDept = val!),
                    decoration: const InputDecoration(labelText: "Department"),
                  ),
                  const SizedBox(height: 15),
                  TextField(controller: _semController, decoration: const InputDecoration(labelText: "Semester")),
                  const SizedBox(height: 15),
                ],

                TextField(controller: _descController, maxLines: 3, decoration: const InputDecoration(labelText: "Description")),
                const SizedBox(height: 20),

                // File Selector UI
                GestureDetector(
                  onTap: _selectFile,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.deepPurple),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.deepPurple.withOpacity(0.05),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_upload, size: 40, color: Colors.deepPurple),
                        const SizedBox(height: 10),
                        Text(_pickedFile == null ? "Select PDF/Document" : "Selected: ${_pickedFile!.name}"),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _uploadNote,
                    child: const Text("Publish to Hub"),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}