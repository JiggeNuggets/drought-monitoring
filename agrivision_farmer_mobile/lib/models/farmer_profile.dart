class FarmerProfile {
  const FarmerProfile({
    required this.name,
    required this.phoneNumber,
    required this.emailAddress,
    required this.fieldLocation,
    required this.password,
  });

  final String name;
  final String phoneNumber;
  final String emailAddress;
  final String fieldLocation;
  final String password;

  bool get isComplete {
    return name.trim().isNotEmpty &&
        phoneNumber.trim().isNotEmpty &&
        isValidEmail(emailAddress) &&
        fieldLocation.trim().isNotEmpty &&
        password.length >= 6;
  }

  static bool isValidEmail(String value) {
    final text = value.trim();
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailPattern.hasMatch(text);
  }

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'emailAddress': emailAddress,
      'fieldLocation': fieldLocation,
      'password': password,
    };
  }

  factory FarmerProfile.fromJson(Map<String, Object?> json) {
    return FarmerProfile(
      name: json['name'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      emailAddress: json['emailAddress'] as String? ?? '',
      fieldLocation: json['fieldLocation'] as String? ?? '',
      password: json['password'] as String? ?? '',
    );
  }

  FarmerProfile copyWith({
    String? name,
    String? phoneNumber,
    String? emailAddress,
    String? fieldLocation,
    String? password,
  }) {
    return FarmerProfile(
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      emailAddress: emailAddress ?? this.emailAddress,
      fieldLocation: fieldLocation ?? this.fieldLocation,
      password: password ?? this.password,
    );
  }
}
