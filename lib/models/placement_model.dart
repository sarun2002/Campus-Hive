import 'package:cloud_firestore/cloud_firestore.dart';

class PlacementModel {
  String id;
  String companyName;
  String jobRole;
  String description;
  String ctc;
  String salaryType; // e.g., "LPA", "Monthly", "Stipend"
  String location; // e.g., "On-campus", "Remote", "Hybrid" or actual City
  List<String> eligibleDepartments;
  List<String> eligibleBatch;
  Timestamp driveDate;
  Timestamp deadlineDate;
  String? registrationLink;
  String? imageUrl;
  int applicationCount;
  String status; // "Open", "Closed", "Completed"
  String postedBy;
  String teacherId;
  bool isActive;
  Timestamp createdAt;

  PlacementModel({
    required this.id,
    required this.companyName,
    required this.jobRole,
    required this.description,
    required this.ctc,
    required this.salaryType,
    required this.location,
    required this.eligibleDepartments,
    required this.eligibleBatch,
    required this.driveDate,
    required this.deadlineDate,
    this.registrationLink,
    this.imageUrl,
    this.applicationCount = 0,
    this.status = "Open",
    required this.postedBy,
    required this.teacherId,
    this.isActive = true,
    required this.createdAt,
  });

  factory PlacementModel.fromMap(Map<String, dynamic> data, String documentId) {
    return PlacementModel(
      id: documentId,
      companyName: data['companyName'] ?? '',
      jobRole: data['jobRole'] ?? '',
      description: data['description'] ?? '',
      ctc: data['ctc'] ?? '',
      salaryType: data['salaryType'] ?? 'LPA',
      location: data['location'] ?? 'On-campus',
      eligibleDepartments: List<String>.from(data['eligibleDepartments'] ?? []),
      eligibleBatch: List<String>.from(data['eligibleBatch'] ?? []),
      driveDate: data['driveDate'] ?? Timestamp.now(),
      deadlineDate: data['deadlineDate'] ?? Timestamp.now(),
      registrationLink: data['registrationLink'],
      imageUrl: data['imageUrl'],
      applicationCount: data['applicationCount'] ?? 0,
      status: data['status'] ?? "Open",
      postedBy: data['postedBy'] ?? 'Unknown',
      teacherId: data['teacherId'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyName': companyName,
      'jobRole': jobRole,
      'description': description,
      'ctc': ctc,
      'salaryType': salaryType,
      'location': location,
      'eligibleDepartments': eligibleDepartments,
      'eligibleBatch': eligibleBatch,
      'driveDate': driveDate,
      'deadlineDate': deadlineDate,
      'registrationLink': registrationLink,
      'imageUrl': imageUrl,
      'applicationCount': applicationCount,
      'status': status,
      'postedBy': postedBy,
      'teacherId': teacherId,
      'isActive': isActive,
      'createdAt': createdAt,
    };
  }
}
