import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import 'widgets/feed_item.dart';
import 'widgets/create_post_button.dart';
import 'widgets/empty_feed_state.dart';
import 'widgets/real_time_indicator.dart';

class SocialFeedPage extends ConsumerStatefulWidget {
  const SocialFeedPage({super.key});

  @override
  ConsumerState<SocialFeedPage> createState() => _SocialFeedPageState();
}

class _SocialFeedPageState extends ConsumerState<SocialFeedPage> {
  final _scrollController = ScrollController();
  bool _isLoading = false;
  bool _showAppBarShadow = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      if (_scrollController.offset > 0 && !_showAppBarShadow) {
        setState(() => _showAppBarShadow = true);
      } else if (_scrollController.offset <= 0 && _showAppBarShadow) {
        setState(() => _showAppBarShadow = false);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final realTimeUpdates = ref.read(realTimeUpdatesProvider);
      realTimeUpdates();
      ref.read(socialFeedPostsProvider.notifier).updateExpiredPosts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshFeed() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    ref.read(newPostsCountProvider.notifier).state = 0;
    setState(() => _isLoading = false);
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    ref.read(newPostsCountProvider.notifier).state = 0;
  }

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(activeSocialPostsProvider);
    final newPostsCount = ref.watch(newPostsCountProvider);

    return WillPopScope(
      onWillPop: () async {
        // Navigate to NearbyPage (home) when back button is pressed
        ref.read(currentTabIndexProvider.notifier).state = 0;
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            'Social Feed',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Colors.black,
            ),
          ),
          backgroundColor: Colors.white,
          elevation: _showAppBarShadow ? 1 : 0,
          centerTitle: false,
          automaticallyImplyLeading: false, // Remove back button
          actions: [
            IconButton(
              onPressed: _refreshFeed,
              icon: const Icon(Icons.refresh, color: Colors.black),
            ),
            if (newPostsCount > 0)
              IconButton(
                onPressed: _scrollToTop,
                icon: Badge(
                  label: Text('$newPostsCount'),
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.arrow_upward, color: Colors.black),
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            // Real-time indicator
            const RealTimeIndicator(),

            // Feed content
            Expanded(
              child: posts.isEmpty
                  ? const EmptyFeedState()
                  : RefreshIndicator(
                color: Colors.orange,
                backgroundColor: Colors.white,
                onRefresh: _refreshFeed,
                child: Stack(
                  children: [
                    ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(top: 8),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return FeedItem(post: post);
                      },
                    ),
                    if (_isLoading)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: LinearProgressIndicator(),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: const CreatePostButton(),
      ),
    );
  }
}