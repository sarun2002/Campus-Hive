import 'package:flutter/material.dart';
import 'listing_model.dart';

const _kCard    = Color(0xFF1C1C1E);
const _kGreen   = Color(0xFF00C97A);
const _kText    = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);

class CategoryFilter extends StatelessWidget {
  final ListingCategory? selected;
  final ValueChanged<ListingCategory?> onSelected;

  const CategoryFilter(
      {super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final categories = [
      (null, 'All', Icons.grid_view_rounded),
      (ListingCategory.books, 'Books', Icons.menu_book_rounded),
      (ListingCategory.electronics, 'Electronics', Icons.devices_rounded),
      (ListingCategory.services, 'Services', Icons.miscellaneous_services_rounded),
    ];

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: categories.map((cat) {
          final isSelected = selected == cat.$1;
          return GestureDetector(
            onTap: () => onSelected(cat.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? _kGreen : _kCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(cat.$3,
                      size: 15,
                      color: isSelected ? Colors.black : _kSubText),
                  const SizedBox(width: 6),
                  Text(cat.$2,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.black : _kSubText)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}