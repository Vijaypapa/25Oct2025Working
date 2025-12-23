import 'package:flutter/foundation.dart';

class FlashConnectPreferences {
  final String meetingTime;
  final String dateType;
  final String selectedInterest;
  final String ageRange;
  final bool publicPlacePreference;
  final double distancePreference;

  const FlashConnectPreferences({
    this.meetingTime = 'Any Time',
    this.dateType = 'Coffee Chat',
    this.selectedInterest = 'All',
    this.ageRange = '23-30',
    this.publicPlacePreference = true,
    this.distancePreference = 10.0,
  });

  FlashConnectPreferences copyWith({
    String? meetingTime,
    String? dateType,
    String? selectedInterest,
    String? ageRange,
    bool? publicPlacePreference,
    double? distancePreference,
  }) {
    return FlashConnectPreferences(
      meetingTime: meetingTime ?? this.meetingTime,
      dateType: dateType ?? this.dateType,
      selectedInterest: selectedInterest ?? this.selectedInterest,
      ageRange: ageRange ?? this.ageRange,
      publicPlacePreference: publicPlacePreference ?? this.publicPlacePreference,
      distancePreference: distancePreference ?? this.distancePreference,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'meetingTime': meetingTime,
      'dateType': dateType,
      'selectedInterest': selectedInterest,
      'ageRange': ageRange,
      'publicPlacePreference': publicPlacePreference,
      'distancePreference': distancePreference,
    };
  }

  factory FlashConnectPreferences.fromJson(Map<String, dynamic> json) {
    return FlashConnectPreferences(
      meetingTime: json['meetingTime'] ?? 'Any Time',
      dateType: json['dateType'] ?? 'Coffee Chat',
      selectedInterest: json['selectedInterest'] ?? 'All',
      ageRange: json['ageRange'] ?? '23-30',
      publicPlacePreference: json['publicPlacePreference'] ?? true,
      distancePreference: (json['distancePreference'] ?? 10.0).toDouble(),
    );
  }
}

@immutable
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
  final FlashConnectPreferences flashConnectPreferences;
  final double? latitude;
  final double? longitude;

  const UserProfile({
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
    this.flashConnectPreferences = const FlashConnectPreferences(),
    this.latitude,
    this.longitude,
  });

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
    FlashConnectPreferences? flashConnectPreferences,
    double? latitude,
    double? longitude,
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
      education: education ?? this.education,
      isFavourite: isFavourite ?? this.isFavourite,
      isBlocked: isBlocked ?? this.isBlocked,
      flashConnectPreferences: flashConnectPreferences ?? this.flashConnectPreferences,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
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
      flashConnectPreferences: json['flashConnectPreferences'] != null
          ? FlashConnectPreferences.fromJson(json['flashConnectPreferences'])
          : const FlashConnectPreferences(),
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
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
      'flashConnectPreferences': flashConnectPreferences.toJson(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}