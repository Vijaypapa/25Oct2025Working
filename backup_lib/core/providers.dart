import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/core/services/verification_service.dart';
import 'package:chattrix/core/services/quota_service.dart';
import 'package:chattrix/core/models/user_profile.dart';
import 'models/flash_connect_filter.dart';

final verificationProvider = FutureProvider<bool>((ref) async {
  return await VerificationService.isVerified;
});

final quotaProvider = FutureProvider<Map<String, int>>((ref) async {
  return await QuotaService.getUsageStats();
});

final currentUserProvider = Provider<UserProfile>((ref) {
  // Mock current user data
  return UserProfile(
    id: 'current_user',
    name: 'Vijay',
    age: 25,
    location: 'Manchester, United States',
    photos: [
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
    ],
    bio: 'Adventure seeker and photography enthusiast',
    interests: ['Photography', 'Travel', 'Music', 'Sports'],
    tags: ['BLEACH', 'ARTIST', 'BEAC'],
    profession: 'Software Developer',
    company: 'Tech Corp',
    education: 'University of Manchester',
  );
});