import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'listing_model.dart';
import 'listing_card.dart';
import 'category_filter.dart';
import 'listing_detail_page.dart';
import 'create_listing_page.dart';

const _kBg      = Color(0xFF0F0F0F);
const _kCard    = Color(0xFF1C1C1E);
const _kGreen   = Color(0xFF00C97A);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);

class MarketplacePage extends StatefulWidget {
  final String userRole;
  const MarketplacePage({super.key, this.userRole = 'Student'});

  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  ListingCategory? _selectedCategory;
  String _searchQuery = '';

  Stream<List<ListingModel>> _listingsStream() {
    Query query = FirebaseFirestore.instance
        .collection('marketplace_listings')
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true);

    if (_selectedCategory != null) {
      query = query.where('category', isEqualTo: _selectedCategory!.name);
    }

    return query.snapshots().map((snap) => snap.docs
        .map((doc) =>
            ListingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Marketplace',
                style: TextStyle(
                    color: _kText, fontWeight: FontWeight.bold, fontSize: 22)),
            Text('Buy & sell on campus',
                style: TextStyle(color: _kSubText, fontSize: 13)),
          ],
        ),
        toolbarHeight: 70,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_rounded, color: _kGreen, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => CreateListingPage(userRole: widget.userRole)),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              style: const TextStyle(color: _kText),
              decoration: InputDecoration(
                hintText: 'Search listings...',
                hintStyle: const TextStyle(color: _kSubText),
                prefixIcon: const Icon(Icons.search_rounded, color: _kSubText),
                filled: true,
                fillColor: _kCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          // Category filter chips
          CategoryFilter(
            selected: _selectedCategory,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
          const SizedBox(height: 8),
          // Listings grid
          Expanded(
            child: StreamBuilder<List<ListingModel>>(
              stream: _listingsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: _kGreen));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.storefront_rounded,
                            size: 64, color: _kSubText.withOpacity(0.4)),
                        const SizedBox(height: 12),
                        const Text('No listings yet',
                            style: TextStyle(color: _kSubText, fontSize: 16)),
                        const SizedBox(height: 4),
                        const Text('Be the first to post!',
                            style: TextStyle(color: _kSubText, fontSize: 13)),
                      ],
                    ),
                  );
                }

                final filtered = snapshot.data!
                    .where((l) => l.title
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase()))
                    .toList();

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return ListingCard(
                      listing: filtered[index],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ListingDetailPage(listing: filtered[index]),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}