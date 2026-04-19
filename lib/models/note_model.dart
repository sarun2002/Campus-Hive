import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String title;
  final String description;
  final String fileUrl;
  final String teacherName;
  final String teacherId;
  final Timestamp uploadDate;
  final int fileSize;

  NoteModel({
    required this.id,
    required this.title,
    required this.description,
    required this.fileUrl,
    required this.teacherName,
    required this.teacherId,
    required this.uploadDate,
    required this.fileSize,
  });

  factory NoteModel.fromMap(Map<String, dynamic> data, String id) {
    return NoteModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      teacherName: data['teacherName'] ?? '',
      teacherId: data['teacherId'] ?? '',
      uploadDate: data['uploadDate'] ?? Timestamp.now(),
      fileSize: data['fileSize'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'fileUrl': fileUrl,
      'teacherName': teacherName,
      'teacherId': teacherId,
      'uploadDate': uploadDate,
      'fileSize': fileSize,
    };
  }
}
