class FriendRequest {
  final String id;
  final String fromUserId;
  final String toUserId;
  final DateTime timestamp;
  final FriendRequestStatus status;

  FriendRequest({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.timestamp,
    this.status = FriendRequestStatus.pending,
  });
}

enum FriendRequestStatus {
  pending,
  accepted,
  declined,
}