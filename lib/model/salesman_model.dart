class Salesman {
  final String id;
  final String adminId;
  final String name;
  final String email;
  final String phone;
  final String distributionId;
  final String profileImage;
  final bool isActive;
  final String password;

  const Salesman({
    required this.id,
    required this.adminId,
    required this.name,
    required this.email,
    required this.phone,
    required this.distributionId,
    this.profileImage = '',
    this.isActive = true,
    this.password = '1234', // default for backward compatibility
  });

  Salesman copyWith({
    String? id,
    String? adminId,
    String? name,
    String? email,
    String? phone,
    String? distributionId,
    String? profileImage,
    bool? isActive,
    String? password,
  }) {
    return Salesman(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      distributionId: distributionId ?? this.distributionId,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      password: password ?? this.password,
    );
  }

  factory Salesman.fromJson(Map<String, dynamic> json) {
    return Salesman(
      id: json['id'] ?? '',
      adminId: json['adminId'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      distributionId: json['distributionId'] ?? '',
      profileImage: json['profileImage'] ?? '',
      isActive: json['isActive'] ?? true,
      password: json['password'] ?? '1234',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminId': adminId,
      'name': name,
      'email': email,
      'phone': phone,
      'distributionId': distributionId,
      'profileImage': profileImage,
      'isActive': isActive,
      'password': password,
    };
  }
}