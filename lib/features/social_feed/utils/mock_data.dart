import '../../../core/models/social_post.dart';
import '../../../core/models/user_profile.dart';

List<SocialPost> getMockSocialPosts() {
  return [
    // Update the mock posts to include replies
    SocialPost(
      id: '1',
      userId: 'user1',
      user: UserProfile(
        id: 'user1',
        name: 'Sarah',
        age: 25,
        bio: 'Love hiking and coffee',
        photos: ['https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150'],
        interests: ['Hiking', 'Coffee', 'Photography'],
        distance: 2.5,
        isOnline: true,
        lastSeen: DateTime.now(),
        isVerified: true,
        location: 'New York',
        tags: ['Adventurous', 'Coffee Lover'],
        profession: 'Photographer',
        company: 'Freelance',
        education: 'Art School',
        isFavourite: false,
        isBlocked: false,
        flashConnectPreferences: FlashConnectPreferences(),
      ),
      type: PostType.text,
      content: 'Just finished an amazing hike! 🏔️ Anyone up for coffee this weekend?',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      expiresAt: DateTime.now().add(const Duration(hours: 22)),
      likeCount: 12,
      replyCount: 2, // Updated reply count
      viewCount: 45,
      backgroundColor: 'orange',
      textColor: 'white',
      replies: [ // NEW: Add some replies
        Reply(
          id: 'reply_1',
          userId: '3', // Mike Johnson
          user: UserProfile(
            id: '3',
            name: 'Mike Johnson',
            age: 30,
            bio: 'Thanks for your help!',
            photos: ['https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400'],
            interests: ['Tech', 'Gaming'],
            distance: 0.8,
            isOnline: true,
            lastSeen: DateTime.now(),
            isVerified: true,
            location: 'Chicago',
            tags: ['Techie'],
            profession: 'Developer',
            company: 'Tech Corp',
            education: 'MIT',
            isFavourite: false,
            isBlocked: false,
            flashConnectPreferences: FlashConnectPreferences(),
          ),
          content: 'That sounds amazing! Which trail did you take?',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          likeCount: 2,
        ),
        Reply(
          id: 'reply_2',
          userId: 'current_user_id',
          user: UserProfile(
            id: 'current_user_id',
            name: 'You',
            age: 25,
            bio: 'This is my bio',
            photos: [],
            interests: ['Music', 'Travel', 'Sports'],
            distance: 0,
            isOnline: true,
            lastSeen: DateTime.now(),
            isVerified: false,
            location: 'Your Location',
            tags: ['Friendly', 'Adventurous'],
            profession: 'Developer',
            company: 'Tech Corp',
            education: 'University',
            isFavourite: false,
            isBlocked: false,
            flashConnectPreferences: FlashConnectPreferences(),
          ),
          content: 'I went to the Blue Mountain trail! Highly recommend it 🌲',
          createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
          likeCount: 1,
        ),
      ],
    ),
  ];
}


