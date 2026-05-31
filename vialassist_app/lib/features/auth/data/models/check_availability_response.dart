class CheckAvailabilityResponse {
  final bool emailAvailable;
  final bool usernameAvailable;
  final List<String> usernameSuggestions;

  CheckAvailabilityResponse({
    required this.emailAvailable,
    required this.usernameAvailable,
    required this.usernameSuggestions,
  });

  factory CheckAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return CheckAvailabilityResponse(
      emailAvailable: json['email_available'] ?? false,
      usernameAvailable: json['username_available'] ?? false,
      usernameSuggestions: List<String>.from(
        json['username_suggestions'] ?? [],
      ),
    );
  }
}