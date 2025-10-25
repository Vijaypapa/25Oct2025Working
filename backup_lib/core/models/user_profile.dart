class UserProfile {
  final String id;
  final String name;
  final int age;
  final String location;
  final List<String> photos;
  final String bio;
  final List<String> interests;
  final List<String> tags;
  final double? distance;
  final bool isVerified;
  final DateTime? lastActive;
  final String profession;
  final String company;
  final String education;
  final bool isOnline;
  final DateTime? lastSeen;

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.location,
    required this.photos,
    this.bio = '',
    this.interests = const [], // Made optional with default value
    this.tags = const [], // Made optional with default value
    this.distance,
    this.isVerified = false,
    this.lastActive,
    this.profession = '',
    this.company = '',
    this.education = '',
    this.isOnline = false,
    this.lastSeen,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      location: json['location'],
      photos: List<String>.from(json['photos']),
      bio: json['bio'] ?? '',
      interests: List<String>.from(json['interests'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      distance: json['distance']?.toDouble(),
      isVerified: json['isVerified'] ?? false,
      lastActive: json['lastActive'] != null ? DateTime.parse(json['lastActive']) : null,
      profession: json['profession'] ?? '',
      company: json['company'] ?? '',
      education: json['education'] ?? '',
      isOnline: json['isOnline'] ?? false,
      lastSeen: json['lastSeen'] != null ? DateTime.parse(json['lastSeen']) : null,
    );
  }
}