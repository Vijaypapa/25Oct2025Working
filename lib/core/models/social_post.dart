import 'user_profile.dart'; // Import your existing UserProfile

enum PostType { text, image, poll }

// Add this Reply class before the SocialPost class
class Reply {
  final String id;
  final String userId;
  final UserProfile user;
  final String content;
  final DateTime createdAt;
  final int likeCount;

  Reply({
    required this.id,
    required this.userId,
    required this.user,
    required this.content,
    required this.createdAt,
    this.likeCount = 0,
  });

  factory Reply.fromJson(Map<String, dynamic> json) {
    return Reply(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      user: UserProfile.fromJson(json['user'] ?? {}),
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      likeCount: json['likeCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'user': user.toJson(),
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likeCount': likeCount,
    };
  }

  Reply copyWith({
    int? likeCount,
  }) {
    return Reply(
      id: id,
      userId: userId,
      user: user,
      content: content,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
    );
  }
}

class SocialPost {
  final String id;
  final String userId;
  final UserProfile user;
  final PostType type;
  final String content;
  final List<String>? imageUrls;
  final Poll? poll;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int likeCount;
  final int replyCount;
  final int viewCount;
  final bool isExpired;
  final String? backgroundColor;
  final String? textColor;
  final List<Reply> replies; // NEW: Add replies field

  SocialPost({
    required this.id,
    required this.userId,
    required this.user,
    required this.type,
    required this.content,
    this.imageUrls,
    this.poll,
    required this.createdAt,
    required this.expiresAt,
    this.likeCount = 0,
    this.replyCount = 0,
    this.viewCount = 0,
    this.isExpired = false,
    this.backgroundColor,
    this.textColor,
    this.replies = const [], // NEW: Initialize with empty list
  });

  factory SocialPost.fromJson(Map<String, dynamic> json) {
    return SocialPost(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      user: UserProfile.fromJson(json['user'] ?? {}),
      type: _parsePostType(json['type'] ?? 'text'),
      content: json['content'] ?? '',
      imageUrls: json['imageUrls'] != null ? List<String>.from(json['imageUrls']) : null,
      poll: json['poll'] != null ? Poll.fromJson(json['poll']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      expiresAt: DateTime.parse(json['expiresAt'] ?? DateTime.now().add(Duration(hours: 24)).toIso8601String()),
      likeCount: json['likeCount'] ?? 0,
      replyCount: json['replyCount'] ?? 0,
      viewCount: json['viewCount'] ?? 0,
      isExpired: json['isExpired'] ?? false,
      backgroundColor: json['backgroundColor'],
      textColor: json['textColor'],
      replies: (json['replies'] as List? ?? []).map((e) => Reply.fromJson(e)).toList(), // NEW: Parse replies
    );
  }

  static PostType _parsePostType(String type) {
    switch (type) {
      case 'image':
        return PostType.image;
      case 'poll':
        return PostType.poll;
      default:
        return PostType.text;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'user': user.toJson(),
      'type': type.toString().split('.').last,
      'content': content,
      'imageUrls': imageUrls,
      'poll': poll?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'likeCount': likeCount,
      'replyCount': replyCount,
      'viewCount': viewCount,
      'isExpired': isExpired,
      'backgroundColor': backgroundColor,
      'textColor': textColor,
      'replies': replies.map((e) => e.toJson()).toList(), // NEW: Include replies
    };
  }

  SocialPost copyWith({
    int? likeCount,
    int? replyCount,
    int? viewCount,
    bool? isExpired,
    List<Reply>? replies, // NEW: Include replies in copyWith
  }) {
    return SocialPost(
      id: id,
      userId: userId,
      user: user,
      type: type,
      content: content,
      imageUrls: imageUrls,
      poll: poll,
      createdAt: createdAt,
      expiresAt: expiresAt,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      viewCount: viewCount ?? this.viewCount,
      isExpired: isExpired ?? this.isExpired,
      backgroundColor: backgroundColor,
      textColor: textColor,
      replies: replies ?? this.replies, // NEW: Copy replies
    );
  }
}

class Poll {
  final String question;
  final List<PollOption> options;
  final int totalVotes;

  Poll({
    required this.question,
    required this.options,
    this.totalVotes = 0,
  });

  factory Poll.fromJson(Map<String, dynamic> json) {
    return Poll(
      question: json['question'] ?? '',
      options: (json['options'] as List? ?? []).map((e) => PollOption.fromJson(e)).toList(),
      totalVotes: json['totalVotes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options.map((e) => e.toJson()).toList(),
      'totalVotes': totalVotes,
    };
  }
}

class PollOption {
  final String text;
  final int voteCount;
  final double percentage;

  PollOption({
    required this.text,
    this.voteCount = 0,
    this.percentage = 0.0,
  });

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      text: json['text'] ?? '',
      voteCount: json['voteCount'] ?? 0,
      percentage: json['percentage'] ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'voteCount': voteCount,
      'percentage': percentage,
    };
  }
}