class Company {
  final String id;
  final String companyName;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final String logoUrl;

  const Company({
    required this.id,
    required this.companyName,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.logoUrl,
  });

  Company copyWith({
    String? id,
    String? companyName,
    String? ownerName,
    String? email,
    String? phone,
    String? address,
    String? logoUrl,
  }) {
    return Company(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      ownerName: ownerName ?? this.ownerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }
}