import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryService {
  // REPLACE THESE WITH YOUR ACTUAL VALUES FROM STEP 1
  static final String cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? "";
  static final String uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? "";

  final CloudinaryPublic cloudinary = CloudinaryPublic(cloudName, uploadPreset, cache: false);

  // Upload Image
  Future<String?> uploadImage(XFile image) async {
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(image.path, resourceType: CloudinaryResourceType.Image),
      );
      return response.secureUrl; // Returns the URL of the uploaded image
    } catch (e) {
      print("Image Upload Error: $e");
      return null;
    }
  }

  // Upload Video
  Future<String?> uploadVideo(XFile video) async {
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(video.path, resourceType: CloudinaryResourceType.Video),
      );
      return response.secureUrl; // Returns the URL of the uploaded video
    } catch (e) {
      print("Video Upload Error: $e");
      return null;
    }
  }

  // Upload Document
  Future<String?> uploadDocument(File file) async {
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(file.path, resourceType: CloudinaryResourceType.Raw),
      );
      return response.secureUrl;
    } catch (e) {
      print("Document Upload Error: $e");
      return null;
    }
  }
}