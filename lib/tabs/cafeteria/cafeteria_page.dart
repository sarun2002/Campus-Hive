import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ─── Model ────────────────────────────────────────────────────────────────────
class MenuItem {
  final String id;
  final String name;
  final double price;
  final String category;
  final String description;
  final bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,
    required this.isAvailable,
  });

  factory MenuItem.fromFirestore(Map<String, dynamic> data, String id) {
    return MenuItem(
      id: id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      category: data['category'] ?? 'Lunch',
      description: data['description'] ?? '',
      isAvailable: data['isAvailable'] ?? true,
    );
  }
}

// ─── Cafeteria Page ───────────────────────────────────────────────────────────
class CafeteriaPage extends StatefulWidget {
  final String userRole;
  const CafeteriaPage({super.key, this.userRole = 'Student'});

  @override
  State<CafeteriaPage> createState() => _CafeteriaPageState();
}

class _CafeteriaPageState extends State<CafeteriaPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String> _categories = ['Breakfast', 'Lunch', 'Snacks'];

  static const _bg = Color(0xFF0F0F0F);
  static const _text = Color(0xFFEEEEEE);
  static const _subText = Color(0xFF999999);

  bool get isAdmin => widget.userRole == 'Admin';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(String cat) {
    switch (cat) {
      case 'Breakfast': return Icons.free_breakfast_rounded;
      case 'Lunch': return Icons.lunch_dining_rounded;
      case 'Snacks': return Icons.fastfood_rounded;
      default: return Icons.restaurant_rounded;
    }
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Breakfast': return const Color(0xFFFF9800);
      case 'Lunch': return const Color(0xFF4CAF50);
      case 'Snacks': return const Color(0xFF7C4DFF);
      default: return const Color(0xFF2196F3);
    }
  }

  void _showAddEditDialog({MenuItem? item}) {
    final nameCtrl = TextEditingController(text: item?.name ?? '');
    final priceCtrl = TextEditingController(
        text: item != null ? item.price.toStringAsFixed(0) : '');
    final descCtrl = TextEditingController(text: item?.description ?? '');
    String selectedCategory = item?.category ?? _categories[_tabController.index];
    bool isAvailable = item?.isAvailable ?? true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModal) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(item == null ? 'Add Menu Item' : 'Edit Item',
                        style: const TextStyle(
                            color: _text, fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close, color: _subText),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _field(nameCtrl, 'Item Name', 'e.g. Masala Dosa'),
                const SizedBox(height: 12),
                _field(priceCtrl, 'Price (₹)', 'e.g. 40',
                    keyboard: TextInputType.number),
                const SizedBox(height: 12),
                _field(descCtrl, 'Description (optional)', 'e.g. Served with chutney'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF2A2A2E),
                      style: const TextStyle(color: _text, fontSize: 14),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setModal(() => selectedCategory = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Available today',
                        style: TextStyle(color: _text, fontSize: 14)),
                    Switch(
                      value: isAvailable,
                      activeColor: Colors.green,
                      onChanged: (v) => setModal(() => isAvailable = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A3A8A),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
                      final data = {
                        'name': nameCtrl.text.trim(),
                        'price': double.tryParse(priceCtrl.text.trim()) ?? 0,
                        'description': descCtrl.text.trim(),
                        'category': selectedCategory,
                        'isAvailable': isAvailable,
                      };
                      if (item == null) {
                        await FirebaseFirestore.instance
                            .collection('cafeteria').add(data);
                      } else {
                        await FirebaseFirestore.instance
                            .collection('cafeteria').doc(item.id).update(data);
                      }
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: Text(item == null ? 'Add Item' : 'Save Changes',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, String hint,
      {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboard,
      style: const TextStyle(color: _text, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: _subText, fontSize: 13),
        hintStyle: const TextStyle(color: Color(0xFF555555), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF2A2A2E),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF3A3A3E))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF3A3A3E))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF1A3A8A), width: 1.5)),
      ),
    );
  }

  void _deleteItem(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text('Delete Item',
            style: TextStyle(color: _text)),
        content: const Text('Are you sure you want to delete this item?',
            style: TextStyle(color: _subText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: _subText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance.collection('cafeteria').doc(id).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Cafeteria',
                style: TextStyle(
                    color: _text, fontWeight: FontWeight.bold, fontSize: 22)),
            Text("Today's Menu",
                style: TextStyle(color: _subText, fontSize: 13)),
          ],
        ),
        toolbarHeight: 70,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: _subText,
          tabs: _categories
              .map((c) => Tab(
                    icon: Icon(_categoryIcon(c), size: 18),
                    text: c,
                  ))
              .toList(),
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF1A3A8A),
              onPressed: () => _showAddEditDialog(),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: _categories.map((category) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('cafeteria')
                .where('category', isEqualTo: category)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_categoryIcon(category),
                          size: 60, color: _categoryColor(category).withOpacity(0.4)),
                      const SizedBox(height: 16),
                      Text('No $category items yet',
                          style: const TextStyle(color: _subText, fontSize: 16)),
                      if (isAdmin)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('Tap + to add items',
                              style: TextStyle(
                                  color: _subText.withOpacity(0.6), fontSize: 13)),
                        ),
                    ],
                  ),
                );
              }

              final items = docs
                  .map((d) => MenuItem.fromFirestore(
                      d.data() as Map<String, dynamic>, d.id))
                  .toList();

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _buildMenuCard(item, category);
                },
              );
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMenuCard(MenuItem item, String category) {
    final color = _categoryColor(category);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isAvailable
              ? color.withOpacity(0.3)
              : Colors.red.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon box
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_categoryIcon(category), color: color, size: 26),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.name,
                            style: const TextStyle(
                                color: _text,
                                fontSize: 15,
                                fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.isAvailable
                              ? Colors.green.withOpacity(0.15)
                              : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.isAvailable ? 'Available' : 'Unavailable',
                          style: TextStyle(
                              color: item.isAvailable ? Colors.green : Colors.red,
                              fontSize: 10,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(item.description,
                        style: const TextStyle(color: _subText, fontSize: 12)),
                  ],
                  const SizedBox(height: 6),
                  Text('₹${item.price.toStringAsFixed(0)}',
                      style: TextStyle(
                          color: color,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            // Admin actions
            if (isAdmin)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: _subText, size: 20),
                    onPressed: () => _showAddEditDialog(item: item),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.red, size: 20),
                    onPressed: () => _deleteItem(item.id),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}