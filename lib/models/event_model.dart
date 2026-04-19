import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  String id;
  String title;
  String description;
  String venue;
  Timestamp eventDate;
  String? imageUrl;
  bool isRegistrationRequired;
  String? registrationLink;
  String postedBy;
  String teacherId;
  bool isActive;
  Timestamp createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.venue,
    required this.eventDate,
    this.imageUrl,
    this.isRegistrationRequired = false,
    this.registrationLink,
    required this.postedBy,
    required this.teacherId,
    this.isActive = true,
    required this.createdAt,
  });

  factory EventModel.fromMap(Map<String, dynamic> data, String documentId) {
    return EventModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      venue: data['venue'] ?? '',
      eventDate: data['eventDate'] ?? Timestamp.now(),
      imageUrl: data['imageUrl'],
      isRegistrationRequired: data['isRegistrationRequired'] ?? false,
      registrationLink: data['registrationLink'],
      postedBy: data['postedBy'] ?? 'Unknown',
      teacherId: data['teacherId'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'venue': venue,
      'eventDate': eventDate,
      'imageUrl': imageUrl,
      'isRegistrationRequired': isRegistrationRequired,
      'registrationLink': registrationLink,
      'postedBy': postedBy,
      'teacherId': teacherId,
      'isActive': isActive,
      'createdAt': createdAt,
    };
  }
}
