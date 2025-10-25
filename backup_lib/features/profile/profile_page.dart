import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/core/providers.dart';
import 'package:chattrix/core/services/verification_service.dart';
import 'package:chattrix/features/profile/photo_verification.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final verificationAsync = ref.watch(verificationProvider);
    final quotaAsync = ref.watch(quotaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ProfileHeader(user: currentUser),
          const SizedBox(height: 24),
          _VerificationStatus(verificationAsync: verificationAsync),
          const SizedBox(height: 24),
          _QuotaStats(quotaAsync: quotaAsync),
          const SizedBox(height: 24),
          _ProfileDetails(user: currentUser),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserProfile user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundImage: NetworkImage(user.photos.first),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: Theme.of(context).textTheme.displayLarge,
              ),
              Text(
                '@${user.name.toLowerCase()}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                user.location,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VerificationStatus extends ConsumerWidget {
  final AsyncValue<bool> verificationAsync;

  const _VerificationStatus({required this.verificationAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: verificationAsync.when(
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Text('Error: $error'),
          data: (isVerified) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isVerified ? Icons.verified : Icons.warning,
                    color: isVerified ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isVerified ? 'Verified' : 'Not Verified',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                isVerified
                    ? 'You have full access to all features'
                    : 'Verify your profile to unlock likes, super likes, and messaging',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (!isVerified) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PhotoVerificationScreen(),
                      ),
                    );
                  },
                  child: const Text('Verify Now'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuotaStats extends StatelessWidget {
  final AsyncValue<Map<String, int>> quotaAsync;

  const _QuotaStats({required this.quotaAsync});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: quotaAsync.when(
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Text('Error: $error'),
          data: (stats) => Column(
            children: [
              _StatRow(
                label: 'Likes Today',
                value: '${stats['likesUsed'] ?? 0}/20',
              ),
              _StatRow(
                label: 'Super Likes',
                value: '${stats['superLikesUsed'] ?? 0}/5',
              ),
              _StatRow(
                label: 'Messages',
                value: '${stats['messagesUsed'] ?? 0}/2',
              ),
              _StatRow(
                label: 'Profiles Viewed',
                value: '${stats['profilesViewed'] ?? 0}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  final UserProfile user;

  const _ProfileDetails({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('About Me', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 16),
            _InfoRow(label: 'Bio', value: user.bio.isEmpty ? 'Not set' : user.bio),
            _InfoRow(label: 'Profession', value: user.profession.isEmpty ? 'Not set' : user.profession),
            _InfoRow(label: 'Company', value: user.company.isEmpty ? 'Not set' : user.company),
            _InfoRow(label: 'Education', value: user.education.isEmpty ? 'Not set' : user.education),
            const SizedBox(height: 16),
            if (user.interests.isNotEmpty) ...[
              Text('Interests', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: user.interests
                    .map((interest) => Chip(
                  label: Text(interest),
                ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}