enum ListingCategory { books, electronics, services }

class ListingModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final ListingCategory category;
  final String sellerName;
  final String sellerContact;
  final String sellerUserId;
  final List<String> imageUrls;
  final DateTime createdAt;
  final bool isAvailable;

  ListingModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.sellerName,
    required this.sellerContact,
    required this.sellerUserId,
    required this.imageUrls,
    required this.createdAt,
    this.isAvailable = true,
  });

  factory ListingModel.fromMap(Map<String, dynamic> map, String id) {
    return ListingModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num).toDouble(),
      category: ListingCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => ListingCategory.books,
      ),
      sellerName: map['sellerName'] ?? '',
      sellerContact: map['sellerContact'] ?? '',
      sellerUserId: map['sellerUserId'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      createdAt: DateTime.parse(map['createdAt']),
      isAvailable: map['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'price': price,
    'category': category.name,
    'sellerName': sellerName,
    'sellerContact': sellerContact,
    'sellerUserId': sellerUserId,
    'imageUrls': imageUrls,
    'createdAt': createdAt.toIso8601String(),
    'isAvailable': isAvailable,
  };
}