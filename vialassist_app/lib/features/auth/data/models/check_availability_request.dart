class CheckAvailabilityRequest {
  final String email;
  final String username;

  CheckAvailabilityRequest({
    required this.email,
    required this.username,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'username': username,
    };
  }
}