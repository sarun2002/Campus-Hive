import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_room_page.dart';
import 'group_chat_page.dart';

const _kBg = Color(0xFF0F0F0F);
const _kCard = Color(0xFF1C1C1E);
const _kText = Color(0xFFEEEEEE);
const _kSubText = Color(0xFF999999);
const _kAccent = Color(0xFF7C4DFF);
const _kDivider = Color(0xFF2A2A2A);

class ChatListPage extends StatefulWidget {
   ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        title: const Text('Messages',
            style: TextStyle(color: _kText, fontWeight: FontWeight.bold, fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _kText),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: _kAccent,
          labelColor: _kAccent,
          unselectedLabelColor: _kSubText,
          tabs: const [
            Tab(text: 'Direct'),
            Tab(text: 'Groups'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _DirectChatsTab(currentUser: _currentUser),
          _GroupChatsTab(currentUser: _currentUser),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _kAccent,
        child: const Icon(Icons.edit_rounded, color: Colors.white),
        onPressed: () => _showNewChatDialog(context),
      ),
    );
  }

  void _showNewChatDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: _kDivider, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('New Conversation',
                style: TextStyle(color: _kText, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _OptionTile(
              icon: Icons.person_rounded,
              title: 'New Direct Message',
              subtitle: 'Chat with a student or teacher',
              onTap: () {
                Navigator.pop(context);
                _showUserSearch(context);
              },
            ),
            const SizedBox(height: 12),
            _OptionTile(
              icon: Icons.group_rounded,
              title: 'New Group',
              subtitle: 'Create a group conversation',
              onTap: () {
                Navigator.pop(context);
                _showCreateGroup(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUserSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (context, scrollController) => _UserSearchSheet(
          currentUser: _currentUser,
          scrollController: scrollController,
        ),
      ),
    );
  }

  void _showCreateGroup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        builder: (context, scrollController) => _CreateGroupSheet(
          currentUser: _currentUser,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

// ── DIRECT CHATS TAB ──────────────────────────────────────────
class _DirectChatsTab extends StatelessWidget {
  final User? currentUser;
  const _DirectChatsTab({required this.currentUser});

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) return const Center(child: Text('Not logged in', style: TextStyle(color: _kSubText)));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .where('participants', arrayContains: currentUser!.uid)
          .where('isGroup', isEqualTo: false)
          .orderBy('lastMessageTime', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _kAccent));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.chat_bubble_outline_rounded, color: _kSubText, size: 60),
                SizedBox(height: 16),
                Text('No direct messages yet', style: TextStyle(color: _kSubText, fontSize: 16)),
                SizedBox(height: 8),
                Text('Tap + to start a conversation', style: TextStyle(color: _kSubText, fontSize: 13)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final chat = snapshot.data!.docs[index];
            final data = chat.data() as Map<String, dynamic>;
            final participants = List<String>.from(data['participants']);
            final otherUserId = participants.firstWhere((id) => id != currentUser!.uid);

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
              builder: (context, userSnap) {
                if (!userSnap.hasData) return const SizedBox();
                final userData = userSnap.data!.data() as Map<String, dynamic>? ?? {};
                final name = userData['name'] ?? 'Unknown';
                final avatar = userData['avatar'] ?? '';
                final lastMsg = data['lastMessage'] ?? '';
                final time = data['lastMessageTime'] as Timestamp?;
                final unread = data['unread_${currentUser!.uid}'] ?? 0;

                return _ChatTile(
                  name: name,
                  avatar: avatar,
                  lastMessage: lastMsg,
                  time: time,
                  unreadCount: unread,
                  isGroup: false,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ChatRoomPage(
                      chatId: chat.id,
                      otherUserId: otherUserId,
                      otherUserName: name,
                      otherUserAvatar: avatar,
                    ),
                  )),
                );
              },
            );
          },
        );
      },
    );
  }
}

// ── GROUP CHATS TAB ───────────────────────────────────────────
class _GroupChatsTab extends StatelessWidget {
  final User? currentUser;
  const _GroupChatsTab({required this.currentUser});

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) return const Center(child: Text('Not logged in', style: TextStyle(color: _kSubText)));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .where('participants', arrayContains: currentUser!.uid)
          .where('isGroup', isEqualTo: true)
          .orderBy('lastMessageTime', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _kAccent));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.group_outlined, color: _kSubText, size: 60),
                SizedBox(height: 16),
                Text('No groups yet', style: TextStyle(color: _kSubText, fontSize: 16)),
                SizedBox(height: 8),
                Text('Tap + to create a group', style: TextStyle(color: _kSubText, fontSize: 13)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final chat = snapshot.data!.docs[index];
            final data = chat.data() as Map<String, dynamic>;
            final groupName = data['groupName'] ?? 'Group';
            final lastMsg = data['lastMessage'] ?? '';
            final time = data['lastMessageTime'] as Timestamp?;
            final unread = data['unread_${currentUser!.uid}'] ?? 0;

            return _ChatTile(
              name: groupName,
              avatar: '',
              lastMessage: lastMsg,
              time: time,
              unreadCount: unread,
              isGroup: true,
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => GroupChatPage(
                  chatId: chat.id,
                  groupName: groupName,
                ),
              )),
            );
          },
        );
      },
    );
  }
}

// ── CHAT TILE ─────────────────────────────────────────────────
class _ChatTile extends StatelessWidget {
  final String name, avatar, lastMessage;
  final Timestamp? time;
  final int unreadCount;
  final bool isGroup;
  final VoidCallback onTap;

  const _ChatTile({
    required this.name, required this.avatar, required this.lastMessage,
    required this.time, required this.unreadCount, required this.isGroup,
    required this.onTap,
  });

  String _formatTime(Timestamp? t) {
    if (t == null) return '';
    final dt = t.toDate();
    final now = DateTime.now();
    if (dt.day == now.day) return '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
    return '${dt.day}/${dt.month}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _kAccent.withOpacity(0.3),
                  backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                  child: avatar.isEmpty
                      ? Icon(isGroup ? Icons.group_rounded : Icons.person_rounded,
                          color: _kAccent, size: 26)
                      : null,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 0, top: 0,
                    child: Container(
                      width: 18, height: 18,
                      decoration: const BoxDecoration(color: _kAccent, shape: BoxShape.circle),
                      child: Center(
                        child: Text('$unreadCount',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(name,
                          style: TextStyle(
                              color: _kText, fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.w500,
                              fontSize: 15)),
                      Text(_formatTime(time),
                          style: TextStyle(
                              color: unreadCount > 0 ? _kAccent : _kSubText, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(lastMessage,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: unreadCount > 0 ? _kText : _kSubText,
                          fontSize: 13,
                          fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── USER SEARCH SHEET ─────────────────────────────────────────
class _UserSearchSheet extends StatefulWidget {
  final User? currentUser;
  final ScrollController scrollController;
  const _UserSearchSheet({required this.currentUser, required this.scrollController});

  @override
  State<_UserSearchSheet> createState() => _UserSearchSheetState();
}

class _UserSearchSheetState extends State<_UserSearchSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: _kDivider, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              const Text('New Message', style: TextStyle(color: _kText, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: _kText),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search students...',
                  hintStyle: const TextStyle(color: _kSubText),
                  prefixIcon: const Icon(Icons.search, color: _kSubText),
                  filled: true,
                  fillColor: _kCard,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: _kAccent));
              final users = snapshot.data!.docs.where((doc) {
                if (doc.id == widget.currentUser?.uid) return false;
                final data = doc.data() as Map<String, dynamic>;
                final name = (data['name'] ?? '').toString().toLowerCase();
                return _query.isEmpty || name.contains(_query);
              }).toList();

              return ListView.builder(
                controller: widget.scrollController,
                itemCount: users.length,
                itemBuilder: (context, i) {
                  final data = users[i].data() as Map<String, dynamic>;
                  final name = data['name'] ?? 'Unknown';
                  final avatar = data['avatar'] ?? '';
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _kAccent.withOpacity(0.3),
                      backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
                      child: avatar.isEmpty ? const Icon(Icons.person_rounded, color: _kAccent) : null,
                    ),
                    title: Text(name, style: const TextStyle(color: _kText)),
                    subtitle: Text(data['role'] ?? '', style: const TextStyle(color: _kSubText, fontSize: 12)),
                    onTap: () async {
                      final chatId = await _getOrCreateChat(users[i].id);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => ChatRoomPage(
                          chatId: chatId,
                          otherUserId: users[i].id,
                          otherUserName: name,
                          otherUserAvatar: avatar,
                        ),
                      ));
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<String> _getOrCreateChat(String otherUserId) async {
    final uid = widget.currentUser!.uid;
    final existing = await FirebaseFirestore.instance
        .collection('chats')
        .where('participants', arrayContains: uid)
        .where('isGroup', isEqualTo: false)
        .get();

    for (final doc in existing.docs) {
      final p = List<String>.from(doc['participants']);
      if (p.contains(otherUserId)) return doc.id;
    }

    final ref = await FirebaseFirestore.instance.collection('chats').add({
      'participants': [uid, otherUserId],
      'isGroup': false,
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }
}

// ── CREATE GROUP SHEET ────────────────────────────────────────
class _CreateGroupSheet extends StatefulWidget {
  final User? currentUser;
  final ScrollController scrollController;
  const _CreateGroupSheet({required this.currentUser, required this.scrollController});

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _nameController = TextEditingController();
  final List<String> _selectedIds = [];
  final List<String> _selectedNames = [];

  Future<void> _createGroup() async {
    if (_nameController.text.trim().isEmpty || _selectedIds.isEmpty) return;
    final uid = widget.currentUser!.uid;
    await FirebaseFirestore.instance.collection('chats').add({
      'participants': [uid, ..._selectedIds],
      'isGroup': true,
      'groupName': _nameController.text.trim(),
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: _kDivider, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              const Text('New Group', style: TextStyle(color: _kText, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: _kText),
                decoration: InputDecoration(
                  hintText: 'Group name...',
                  hintStyle: const TextStyle(color: _kSubText),
                  filled: true, fillColor: _kCard,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              if (_selectedNames.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: _selectedNames.map((n) => Chip(
                    label: Text(n, style: const TextStyle(color: _kText, fontSize: 12)),
                    backgroundColor: _kAccent.withOpacity(0.3),
                    deleteIconColor: _kSubText,
                    onDeleted: () {
                      final i = _selectedNames.indexOf(n);
                      setState(() { _selectedIds.removeAt(i); _selectedNames.removeAt(i); });
                    },
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: _kAccent));
              final users = snapshot.data!.docs.where((d) => d.id != widget.currentUser?.uid).toList();
              return ListView.builder(
                controller: widget.scrollController,
                itemCount: users.length,
                itemBuilder: (context, i) {
                  final data = users[i].data() as Map<String, dynamic>;
                  final name = data['name'] ?? 'Unknown';
                  final selected = _selectedIds.contains(users[i].id);
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _kAccent.withOpacity(0.3),
                      child: const Icon(Icons.person_rounded, color: _kAccent),
                    ),
                    title: Text(name, style: const TextStyle(color: _kText)),
                    trailing: selected
                        ? const Icon(Icons.check_circle_rounded, color: _kAccent)
                        : const Icon(Icons.circle_outlined, color: _kSubText),
                    onTap: () => setState(() {
                      if (selected) { _selectedIds.remove(users[i].id); _selectedNames.remove(name); }
                      else { _selectedIds.add(users[i].id); _selectedNames.add(name); }
                    }),
                  );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _createGroup,
              style: ElevatedButton.styleFrom(
                backgroundColor: _kAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Create Group', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── OPTION TILE ───────────────────────────────────────────────
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _OptionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _kBg, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(color: _kAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: _kAccent, size: 24),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: _kText, fontWeight: FontWeight.w600, fontSize: 15)),
                Text(subtitle, style: const TextStyle(color: _kSubText, fontSize: 12)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded, color: _kSubText, size: 14),
          ],
        ),
      ),
    );
  }
}