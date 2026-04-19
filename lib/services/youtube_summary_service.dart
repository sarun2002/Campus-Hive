import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class YoutubeSummaryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final YoutubeExplode _yt = YoutubeExplode();
  
  // Rate limit constants
  static const int MAX_SUMMARIES_PER_DAY = 5;

  /// Validates if string is a youtube link and gets the ID
  String? extractVideoId(String url) {
    try {
      final videoId = VideoId.parseVideoId(url);
      return videoId;
    } catch (e) {
      return null;
    }
  }

  /// Check user rate limits. Throws exception if exceeded.
  Future<void> _checkRateLimit() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User not authenticated.");

    final userRef = _firestore.collection('users').doc(user.uid);
    
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      if (!snapshot.exists) return; // Ignore if user doc doesn't exist yet

      final data = snapshot.data()!;
      int dailyCount = data['dailySummaryCount'] ?? 0;
      Timestamp? lastDateTs = data['lastSummaryDate'];

      final now = DateTime.now();
      
      // If no last date or if last date was before today (local time consideration simplified here)
      bool isNewDay = true;
      if (lastDateTs != null) {
        final lastDate = lastDateTs.toDate();
        if (lastDate.year == now.year && lastDate.month == now.month && lastDate.day == now.day) {
          isNewDay = false;
        }
      }

      if (isNewDay) {
        transaction.update(userRef, {
          'dailySummaryCount': 1,
          'lastSummaryDate': Timestamp.now(),
        });
      } else {
        if (dailyCount >= MAX_SUMMARIES_PER_DAY) {
          throw Exception("Daily limit of $MAX_SUMMARIES_PER_DAY summaries reached. Please try again tomorrow.");
        }
        transaction.update(userRef, {
          'dailySummaryCount': dailyCount + 1,
        });
      }
    });
  }

  /// Get Video Metadata
  Future<Map<String, String>> getVideoMetadata(String videoIdStr) async {
    final video = await _yt.videos.get(videoIdStr);
    return {
      'title': video.title,
      'thumbnail': video.thumbnails.highResUrl,
    };
  }

  /// Core Generation Logic
  Future<String> generateSummary({
    required String videoUrl,
    required String summaryType,
  }) async {
    final videoIdStr = extractVideoId(videoUrl);
    if (videoIdStr == null) {
      throw Exception("Invalid YouTube URL.");
    }

    // 1. Check if cached internally
    // We append the summary type to the doc ID to cache different types of summaries for the same video.
    final cacheId = "${videoIdStr}_${summaryType.replaceAll(' ', '_')}";
    final cacheRef = _firestore.collection('video_summaries').doc(cacheId);
    
    final cacheSnapshot = await cacheRef.get();
    if (cacheSnapshot.exists) {
      return cacheSnapshot.data()!['summary'];
    }

    // 2. Not cached. Check rate limits before doing heavy work.
    await _checkRateLimit();

    // 3. Fetch Transcript
    String transcriptText = "";
    try {
      final manifest = await _yt.videos.closedCaptions.getManifest(videoIdStr);
      if (manifest.tracks.isEmpty) {
        throw Exception("No Closed Captions (Subtitles) found for this video.");
      }
      
      // Get the first available (usually English or auto-generated)
      final trackInfo = manifest.tracks.first;
      final closedCaptionTrack = await _yt.videos.closedCaptions.get(trackInfo);
      
      // Extract text, dropping timestamps
      transcriptText = closedCaptionTrack.captions.map((e) => e.text).join(" ");
      
      if (transcriptText.trim().isEmpty) throw Exception("Transcript is empty.");
      
      // Basic Truncation for MVP: Gemini 1.5 Flash supports 1 million tokens, but let's be safe.
      if (transcriptText.length > 80000) {
        transcriptText = transcriptText.substring(0, 80000); 
      }
    } catch (e) {
      if (e.toString().contains("No Closed Captions")) rethrow;
      throw Exception("Failed to fetch transcript: $e");
    }

    // 4. Hit Gemini API
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception("Gemini API Key is missing. Please add GEMINI_API_KEY to your .env file.");
    }

    // Structured Prompt Engineering depending on Type
    String prompt = "";
    if (summaryType == "Short Summary") {
      prompt = '''You are an academic assistant. Strictly provide a 5-6 sentence short summary of the following YouTube transcript. Keep it highly concise. 
      Transcript: $transcriptText''';
    } else if (summaryType == "Bullet Points") {
      prompt = '''You are an academic assistant. Summarize the following YouTube transcript clearly using bullet points. Focus on key concepts and definitions. 
      Transcript: $transcriptText''';
    } else { // Detailed Summary
      prompt = '''You are an academic assistant. Provide a detailed summary of the following YouTube transcript. Break it down into logical headings, highlight important definitions in bold, and remove filler words. 
      Transcript: $transcriptText''';
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );

      final response = await model.generateContent([Content.text(prompt)]);
      final summaryResult = response.text ?? "Summary generation failed.";

      // 5. Cache it for next time
      final videoMeta = await getVideoMetadata(videoIdStr);
      await cacheRef.set({
        'videoId': videoIdStr,
        'videoTitle': videoMeta['title'] ?? 'Unknown',
        'summary': summaryResult,
        'summaryType': summaryType,
        'createdAt': Timestamp.now(),
        'generatedBy': _auth.currentUser?.uid ?? 'Unknown',
      });

      return summaryResult;
    } catch (e) {
      throw Exception("Failed to generate AI summary: $e");
    }
  }

  void dispose() {
    _yt.close();
  }
}
