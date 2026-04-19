import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'listing_model.dart';

const _kBg      = Color(0xFF0F0F0F);
const _kCard    = Color(0xFF1C1C1E);
const _kGreen   = Color(0xFF00C97A);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);

class ListingDetailPage extends StatefulWidget {
  final ListingModel listing;
  const ListingDetailPage({super.key, required this.listing});

  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  int _currentImage = 0;

  String get _categoryLabel {
    switch (widget.listing.category) {
      case ListingCategory.books:       return 'Books & Notes';
      case ListingCategory.electronics: return 'Electronics';
      case ListingCategory.services:    return 'Services';
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final isOwner =
        FirebaseAuth.instance.currentUser?.uid == listing.sellerUserId;

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: _kText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Listing Detail',
            style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Image carousel ─────────────────────────────────────────────
            if (listing.imageUrls.isNotEmpty) ...[
              SizedBox(
                height: 240,
                child: Stack(
                  children: [
                    // Swipeable pages
                    PageView.builder(
                      itemCount: listing.imageUrls.length,
                      onPageChanged: (i) =>
                          setState(() => _currentImage = i),
                      itemBuilder: (context, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(
                          listing.imageUrls[i],
                          height: 240,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) =>
                              progress == null
                                  ? child
                                  : Container(
                                      height: 240,
                                      decoration: BoxDecoration(
                                        color: _kCard,
                                        borderRadius:
                                            BorderRadius.circular(18),
                                      ),
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                            color: _kGreen,
                                            strokeWidth: 2),
                                      ),
                                    ),
                          errorBuilder: (_, __, ___) => Container(
                            height: 240,
                            decoration: BoxDecoration(
                              color: _kCard,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(Icons.broken_image_rounded,
                                size: 64, color: _kSubText),
                          ),
                        ),
                      ),
                    ),

                    // Image count badge (top right)
                    if (listing.imageUrls.length > 1)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_currentImage + 1}/${listing.imageUrls.length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),

                    // Dot indicators (bottom center)
                    if (listing.imageUrls.length > 1)
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            listing.imageUrls.length,
                            (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              width: _currentImage == i ? 18 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _currentImage == i
                                    ? _kGreen
                                    : Colors.white.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ] else ...[
              // No image placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  color: _kCard,
                  child: const Icon(Icons.image_rounded,
                      size: 64, color: _kSubText),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // ── Title + Price ──────────────────────────────────────────────
            Text(listing.title,
                style: const TextStyle(
                    color: _kText,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('₹${listing.price.toStringAsFixed(0)}',
                style: const TextStyle(
                    color: _kGreen,
                    fontSize: 26,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // ── Category badge ─────────────────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_categoryLabel,
                  style: const TextStyle(color: _kSubText, fontSize: 12)),
            ),
            const SizedBox(height: 20),

            // ── Description ────────────────────────────────────────────────
            const Text('Description',
                style: TextStyle(
                    color: _kText,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(listing.description,
                style: const TextStyle(
                    color: _kSubText, fontSize: 14, height: 1.5)),
            const SizedBox(height: 24),

            // ── Seller info ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _kGreen.withOpacity(0.2),
                    child:
                        const Icon(Icons.person_rounded, color: _kGreen),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(listing.sellerName,
                          style: const TextStyle(
                              color: _kText,
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                      const SizedBox(height: 2),
                      const Text('Seller',
                          style: TextStyle(
                              color: _kSubText, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            // ── Contact buttons (only for non-owners) ──────────────────────
            if (!isOwner) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  // Call button
                  Expanded(
                    child: GestureDetector(
                      onTap: () => launchUrl(
                          Uri.parse('tel:${listing.sellerContact}')),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: _kCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _kGreen.withOpacity(0.4)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.call_rounded,
                                color: _kGreen, size: 20),
                            SizedBox(width: 8),
                            Text('Call',
                                style: TextStyle(
                                    color: _kGreen,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Chat button
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Uncomment when wiring to your chat module:
                        // Navigator.push(context, MaterialPageRoute(
                        //   builder: (_) => ChatPage(
                        //     receiverId: listing.sellerUserId,
                        //     receiverName: listing.sellerName,
                        //   )));
                      },
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF001A10),
                              Color(0xFF004D2A)
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat_rounded,
                                color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text('Chat',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}