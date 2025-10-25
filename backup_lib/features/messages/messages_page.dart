import 'package:flutter/material.dart';
import 'package:chattrix/core/models/user_profile.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: ListView(
        children: [
          // TODO: Implement conversations list
          ListTile(
            leading: const CircleAvatar(
              backgroundImage: NetworkImage(
                  'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400'),
            ),
            title: const Text('Hiteshi'),
            subtitle: const Text('Hey there! 👋'),
            trailing: const Text('2m ago'),
            onTap: () {
              // Navigate to chat screen
            },
          ),
        ],
      ),
    );
  }
}