class FamilyUser {
  final String fullName;
  final String phoneNumber;
  final String email;
  final String password;
  final bool termsAccepted;

  FamilyUser({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.password,
    required this.termsAccepted,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'password': password,
      'termsAccepted': termsAccepted,
    };
  }

  factory FamilyUser.fromJson(Map<String, dynamic> json) {
    return FamilyUser(
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      termsAccepted: json['termsAccepted'] as bool? ?? false,
    );
  }
}

class ProfessionalUser {
  final String fullName;
  final String phoneNumber;
  final String email;
  final String password;
  final String education;
  final String certifications;
  final String workExperience;
  final double servicePrice;
  final List<String> documentPaths;
  final bool termsAccepted;

  ProfessionalUser({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.password,
    required this.education,
    required this.certifications,
    required this.workExperience,
    required this.servicePrice,
    required this.documentPaths,
    required this.termsAccepted,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'password': password,
      'education': education,
      'certifications': certifications,
      'workExperience': workExperience,
      'servicePrice': servicePrice,
      'documentPaths': documentPaths,
      'termsAccepted': termsAccepted,
    };
  }

  factory ProfessionalUser.fromJson(Map<String, dynamic> json) {
    return ProfessionalUser(
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      education: json['education'] as String,
      certifications: json['certifications'] as String,
      workExperience: json['workExperience'] as String,
      servicePrice: (json['servicePrice'] as num?)?.toDouble() ?? 0.0,
      documentPaths: (json['documentPaths'] as List<dynamic>?)?.map((e) => e as String).toList() ?? <String>[],
      termsAccepted: json['termsAccepted'] as bool? ?? false,
    );
  }
}


