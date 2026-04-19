import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/youtube_summary_service.dart';

class YoutubeSummarizerPage extends StatefulWidget {
  const YoutubeSummarizerPage({super.key});

  @override
  State<YoutubeSummarizerPage> createState() => _YoutubeSummarizerPageState();
}

class _YoutubeSummarizerPageState extends State<YoutubeSummarizerPage> {
  final _urlController = TextEditingController();
  final YoutubeSummaryService _service = YoutubeSummaryService();

  String _summaryType = "Detailed Summary";
  final List<String> _types = [
    "Short Summary",
    "Detailed Summary",
    "Bullet Points",
  ];

  bool _isLoadingPreview = false;
  bool _isGenerating = false;

  Map<String, String>? _videoMeta;
  String? _generatedSummary;
  String? _errorMessage;

  // ── Dark theme colors ──────────────────────────────────────
  static const _bg = Color(0xFF121212);
  static const _surface = Color(0xFF1A1A1A);
  static const _card = Color(0xFF1E1E1E);
  static const _divider = Color(0xFF2A2A2A);
  static const _accent = Color(0xFFFF3D3D);
  static const _textPrimary = Color(0xFFEEEEEE);
  static const _textSecondary = Color(0xFF9E9E9E);

  @override
  void dispose() {
    _urlController.dispose();
    _service.dispose();
    super.dispose();
  }

  void _loadPreview(String url) async {
    final videoId = _service.extractVideoId(url);
    if (videoId == null) return;

    setState(() {
      _isLoadingPreview = true;
      _errorMessage = null;
      _generatedSummary = null;
    });

    try {
      final meta = await _service.getVideoMetadata(videoId);
      setState(() {
        _videoMeta = meta;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load video preview.')),
      );
    } finally {
      if (mounted) setState(() => _isLoadingPreview = false);
    }
  }

  Future<void> _generate() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a YouTube link.')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
      _generatedSummary = null;
    });

    try {
      final summary = await _service.generateSummary(
        videoUrl: url,
        summaryType: _summaryType,
      );
      setState(() {
        _generatedSummary = summary;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _copyToClipboard() {
    if (_generatedSummary != null) {
      Clipboard.setData(ClipboardData(text: _generatedSummary!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Summary Copied to Clipboard!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text(
          "AI Video Summarizer",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // URL Input Card
            Container(
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _divider, width: 0.5),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Paste YouTube Link",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _urlController,
                    style: const TextStyle(color: _textPrimary),
                    decoration: InputDecoration(
                      hintText: "https://youtube.com/watch?v=...",
                      hintStyle: const TextStyle(color: _textSecondary),
                      prefixIcon: const Icon(Icons.link, color: _accent),
                      filled: true,
                      fillColor: _surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _accent,
                          width: 1.5,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                    onChanged: (val) {
                      if (val.contains("youtube.com") ||
                          val.contains("youtu.be")) {
                        _loadPreview(val);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _summaryType,
                    dropdownColor: _card,
                    style: const TextStyle(color: _textPrimary),
                    decoration: InputDecoration(
                      labelText: "Summary Format",
                      labelStyle: const TextStyle(color: _textSecondary),
                      filled: true,
                      fillColor: _surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: _accent,
                          width: 1.5,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                    items: _types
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
                      if (val != null) setState(() => _summaryType = val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Video Preview Loader
            if (_isLoadingPreview)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: _accent),
                ),
              ),

            // Video Preview
            if (!_isLoadingPreview && _videoMeta != null)
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _divider, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      _videoMeta!['thumbnail']!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        _videoMeta!['title']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Generate Button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  disabledBackgroundColor: const Color(0xFF2A1A1A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: _isGenerating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.auto_awesome, color: Colors.white),
                label: Text(
                  _isGenerating
                      ? "Analyzing Video & Transcript..."
                      : "Generate AI Summary",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Error Message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D1515),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF5C2020)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFEF9A9A)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Color(0xFFEF9A9A)),
                      ),
                    ),
                  ],
                ),
              ),

            // Generated Summary
            if (_generatedSummary != null) ...[
              const Row(
                children: [
                  Icon(Icons.subject, color: Color(0xFFCE93D8)),
                  SizedBox(width: 8),
                  Text(
                    "AI Generated Summary",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: _textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _divider, width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _generatedSummary!,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Divider(color: _divider),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: _copyToClipboard,
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text("Copy to clipboard"),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFCE93D8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
