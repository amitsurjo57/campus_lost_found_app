import 'package:campus_lost_found/screens/item_details_screen.dart';
import 'package:campus_lost_found/services/api_service.dart';
import 'package:campus_lost_found/services/shared_preferences_service.dart';
import 'package:flutter/material.dart';

import '../models/post_model.dart';
import '../utils/app_theme.dart';
import '../widgets/item_card.dart';
import 'auth_screen.dart';
import 'post_item_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  bool _inProgress = false;
  String? userEmail;
  final List<PostModel> _posts = [];

  @override
  void initState() {
    super.initState();
    _getUserData();
    _getPosts();
  }

  Future<void> _getUserData() async {
    userEmail = await SharedPreferencesService.getUserEmail();
    setState(() {});
  }

  Future<void> _getPosts() async {
    _inProgress = true;
    setState(() {});

    List rawPostList = await ApiService.getPosts();

    _posts.clear();

    for (var post in rawPostList) {
      final PostModel postModel = PostModel.fromJson(post);

      _posts.add(postModel);
    }

    _inProgress = false;
    setState(() {});
  }

  Future<void> _openPostScreen() async {
    if (userEmail == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => AuthScreen()),
      );
    } else {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => PostItemScreen()),
      );
      await _getPosts();
      setState(() {});
    }
  }

  Future<void> _openDetailsScreen(PostModel item) async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ItemDetailsScreen(postModel: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.school, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('Campus Lost & Found'),
          ],
        ),
        actions: [
          if (userEmail != null) ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Chip(
                  avatar: const Icon(Icons.person, size: 16),
                  label: Text(
                    userEmail!.split('@').first,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                SharedPreferencesService.clearData();
                userEmail = null;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully')),
                );
                setState(() {});
              },
            ),
          ] else
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              ),
              icon: const Icon(Icons.login, size: 16),
              label: const Text('Login / Signup'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          if (_inProgress)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_posts.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: AppTheme.textMuted),
                      SizedBox(height: 16),
                      Text(
                        'No posts available',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _calculateCrossAxisCount(context),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.70,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final item = _posts[index];
                  return ItemCard(
                    item: item,
                    onTap: () => _openDetailsScreen(item),
                    onActionButtonTap: () async {
                      await ApiService.deletePost(itemId: item.itemId ?? "");
                      await _getPosts();
                    },
                  );
                }, childCount: _posts.length),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPostScreen,
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'CREATE POST',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  int _calculateCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return 1;
    if (width < 900) return 2;
    if (width < 1200) return 3;
    return 4;
  }
}
