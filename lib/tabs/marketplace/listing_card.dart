import 'package:flutter/material.dart';
import 'listing_model.dart';

const _kCard    = Color(0xFF1C1C1E);
const _kGreen   = Color(0xFF00C97A);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);

class ListingCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback onTap;

  const ListingCard({super.key, required this.listing, required this.onTap});

  IconData get _categoryIcon {
    switch (listing.category) {
      case ListingCategory.books:
        return Icons.menu_book_rounded;
      case ListingCategory.electronics:
        return Icons.devices_rounded;
      case ListingCategory.services:
        return Icons.miscellaneous_services_rounded;
    }
  }

  String get _categoryLabel {
    switch (listing.category) {
      case ListingCategory.books:      return 'Books';
      case ListingCategory.electronics: return 'Electronics';
      case ListingCategory.services:   return 'Services';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image or placeholder
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: listing.imageUrls.isNotEmpty
                  ? Image.network(
                      listing.imageUrls.first,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: _kText,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                  const SizedBox(height: 6),
                  Text('₹${listing.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: _kGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(_categoryIcon, size: 12, color: _kSubText),
                      const SizedBox(width: 4),
                      Text(_categoryLabel,
                          style: const TextStyle(
                              fontSize: 11, color: _kSubText)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: 120,
      width: double.infinity,
      color: const Color(0xFF2A2A2C),
      child: Icon(_categoryIcon, size: 40, color: _kSubText.withOpacity(0.4)),
    );
  }
}