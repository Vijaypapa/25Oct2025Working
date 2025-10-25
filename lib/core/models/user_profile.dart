class UserProfile {
  final String id;
  final String name;
  final int age;
  final String? bio;
  final List<String> photos;
  final List<String> interests;
  final double distance;
  final bool isOnline;
  final DateTime lastSeen;
  final bool isVerified;
  final String? location;
  final List<String> tags;
  final String? profession;
  final String? company;
  final String? education;
  final bool isFavourite;
  final bool isBlocked;

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    this.bio,
    required this.photos,
    required this.interests,
    required this.distance,
    required this.isOnline,
    required this.lastSeen,
    required this.isVerified,
    this.location,
    required this.tags,
    this.profession,
    this.company,
    this.education,
    this.isFavourite = false,
    this.isBlocked = false,
  });

  // Add copyWith method for updating fields
  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? bio,
    List<String>? photos,
    List<String>? interests,
    double? distance,
    bool? isOnline,
    DateTime? lastSeen,
    bool? isVerified,
    String? location,
    List<String>? tags,
    String? profession,
    String? company,
    String? education,
    bool? isFavourite,
    bool? isBlocked,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      bio: bio ?? this.bio,
      photos: photos ?? this.photos,
      interests: interests ?? this.interests,
      distance: distance ?? this.distance,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isVerified: isVerified ?? this.isVerified,
      location: location ?? this.location,
      tags: tags ?? this.tags,
      profession: profession ?? this.profession,
      company: company ?? this.company,
      education: education ?? this.education, // FIXED: Changed 'eduation' to 'education'
      isFavourite: isFavourite ?? this.isFavourite,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      bio: json['bio'],
      photos: List<String>.from(json['photos'] ?? []),
      interests: List<String>.from(json['interests'] ?? []),
      distance: (json['distance'] ?? 0).toDouble(),
      isOnline: json['isOnline'] ?? false,
      lastSeen: DateTime.parse(json['lastSeen'] ?? DateTime.now().toIso8601String()),
      isVerified: json['isVerified'] ?? false,
      location: json['location'],
      tags: List<String>.from(json['tags'] ?? []),
      profession: json['profession'],
      company: json['company'],
      education: json['education'],
      isFavourite: json['isFavourite'] ?? false,
      isBlocked: json['isBlocked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'bio': bio,
      'photos': photos,
      'interests': interests,
      'distance': distance,
      'isOnline': isOnline,
      'lastSeen': lastSeen.toIso8601String(),
      'isVerified': isVerified,
      'location': location,
      'tags': tags,
      'profession': profession,
      'company': company,
      'education': education,
      'isFavourite': isFavourite,
      'isBlocked': isBlocked,
    };
  }
}