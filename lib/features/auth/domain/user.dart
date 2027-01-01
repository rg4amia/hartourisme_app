class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.emailVerified,
    required this.isHost,
    this.hostVerification,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final bool emailVerified;
  final bool isHost;

  /// `not_submitted`, `pending`, `approved` ou `rejected`.
  final String? hostVerification;

  String get fullName => '$firstName $lastName'.trim();
}
