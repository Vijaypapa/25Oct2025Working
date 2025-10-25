enum VerificationStatus {
  pending,
  inProgress,
  approved,
  rejected,
}

class VerificationRequest {
  final String id;
  final String userId;
  final String verificationPhoto;
  final DateTime submittedAt;
  final VerificationStatus status;
  final String? reason;

  VerificationRequest({
    required this.id,
    required this.userId,
    required this.verificationPhoto,
    required this.submittedAt,
    required this.status,
    this.reason,
  });
}