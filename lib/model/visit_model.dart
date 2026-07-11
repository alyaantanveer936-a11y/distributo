class Visit {
  final String id;
  final String adminId;
  final String salesmanId;
  final String shopId;
  final String shopName;
  final String? shopImageUrl;
  final DateTime visitDate;
  final String remarks;
  final double latitude;
  final double longitude;
  final bool orderPlaced;

  const Visit({
    required this.id,
    required this.adminId,
    required this.salesmanId,
    required this.shopId,
    required this.shopName,
    this.shopImageUrl,
    required this.visitDate,
    required this.remarks,
    required this.latitude,
    required this.longitude,
    this.orderPlaced = false,
  });

  Visit copyWith({
    String? id,
    String? adminId,
    String? salesmanId,
    String? shopId,
    String? shopName,
    String? shopImageUrl,
    DateTime? visitDate,
    String? remarks,
    double? latitude,
    double? longitude,
    bool? orderPlaced,
  }) {
    return Visit(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      salesmanId: salesmanId ?? this.salesmanId,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      shopImageUrl: shopImageUrl ?? this.shopImageUrl,
      visitDate: visitDate ?? this.visitDate,
      remarks: remarks ?? this.remarks,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      orderPlaced: orderPlaced ?? this.orderPlaced,
    );
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      id: json['id'] ?? '',
      adminId: json['adminId'] ?? '',
      salesmanId: json['salesmanId'] ?? '',
      shopId: json['shopId'] ?? '',
      shopName: json['shopName'] ?? '',
      shopImageUrl: json['shopImageUrl'],
      visitDate: json['visitDate'] != null ? DateTime.parse(json['visitDate']) : DateTime.now(),
      remarks: json['remarks'] ?? '',
      latitude: json['latitude'] ?? 0.0,
      longitude: json['longitude'] ?? 0.0,
      orderPlaced: json['orderPlaced'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminId': adminId,
      'salesmanId': salesmanId,
      'shopId': shopId,
      'shopName': shopName,
      'shopImageUrl': shopImageUrl,
      'visitDate': visitDate.toIso8601String(),
      'remarks': remarks,
      'latitude': latitude,
      'longitude': longitude,
      'orderPlaced': orderPlaced,
    };
  }
}