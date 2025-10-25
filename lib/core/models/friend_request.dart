class FriendRequest {
  final String id;
  final String fromUserId;
  final String toUserId;
  final DateTime sentAt;
  final RequestStatus status;
  final String? message;

  FriendRequest({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.sentAt,
    this.status = RequestStatus.pending,
    this.message,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    return FriendRequest(
      id: json['id'] ?? '',
      fromUserId: json['fromUserId'] ?? '',
      toUserId: json['toUserId'] ?? '',
      sentAt: DateTime.parse(json['sentAt'] ?? DateTime.now().toIso8601String()),
      status: RequestStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => RequestStatus.pending,
      ),
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'sentAt': sentAt.toIso8601String(),
      'status': status.name,
      'message': message,
    };
  }
}

enum RequestStatus {
  pending,
  accepted,
  rejected,
}