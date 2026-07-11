class Shop {
  final String id;
  final String adminId;
  final String shopName;
  final String ownerName;
  final String phone;
  final String address;
  final String distributionId;
  final double latitude;
  final double longitude;
  final bool isPending;

  const Shop({
    required this.id,
    required this.adminId,
    required this.shopName,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.distributionId,
    required this.latitude,
    required this.longitude,
    this.isPending = false,
  });

  Shop copyWith({
    String? id,
    String? adminId,
    String? shopName,
    String? ownerName,
    String? phone,
    String? address,
    String? distributionId,
    double? latitude,
    double? longitude,
    bool? isPending,
  }) {
    return Shop(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      shopName: shopName ?? this.shopName,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      distributionId: distributionId ?? this.distributionId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isPending: isPending ?? this.isPending,
    );
  }

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] ?? '',
      adminId: json['adminId'] ?? '',
      shopName: json['shopName'] ?? '',
      ownerName: json['ownerName'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      distributionId: json['distributionId'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminId': adminId,
      'shopName': shopName,
      'ownerName': ownerName,
      'phone': phone,
      'address': address,
      'distributionId': distributionId,
      'latitude': latitude,
      'longitude': longitude,
      'isPending': isPending,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Shop &&
      other.id == id &&
      other.adminId == adminId &&
      other.shopName == shopName &&
      other.ownerName == ownerName &&
      other.phone == phone &&
      other.address == address &&
      other.distributionId == distributionId &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.isPending == isPending;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      adminId.hashCode ^
      shopName.hashCode ^
      ownerName.hashCode ^
      phone.hashCode ^
      address.hashCode ^
      distributionId.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      isPending.hashCode;
  }
}