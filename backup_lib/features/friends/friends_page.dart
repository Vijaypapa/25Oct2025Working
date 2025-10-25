import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:chattrix/core/models/user_profile.dart';

class FriendsPage extends StatelessWidget {
  const FriendsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Friends'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Who Added You'),
              Tab(text: 'Friend Requests'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _WhoAddedYouTab(),
            _FriendRequestsTab(),
          ],
        ),
      ),
    );
  }
}

class _WhoAddedYouTab extends StatelessWidget {
  const _WhoAddedYouTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const CircleAvatar(
            backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'),
          ),
          title: const Text('Hiteshi'),
          subtitle: const Text('Added you as friend'),
          trailing: TextButton(
            onPressed: () {
              // Add back
            },
            child: const Text('Add Back'),
          ),
        ),
      ],
    );
  }
}

class _FriendRequestsTab extends StatelessWidget {
  const _FriendRequestsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Slidable(
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (context) {
                  // Accept request
                },
                backgroundColor: Colors.green,
                icon: Icons.check,
                label: 'Accept',
              ),
              SlidableAction(
                onPressed: (context) {
                  // Decline request
                },
                backgroundColor: Colors.red,
                icon: Icons.close,
                label: 'Decline',
              ),
            ],
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundImage: NetworkImage(
                  'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400'),
            ),
            title: const Text('a1rz'),
            subtitle: const Text('Sent you a friend request'),
            trailing: const Text('1h ago'),
          ),
        ),
      ],
    );
  }
}
