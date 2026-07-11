class Distribution {
  final String id;
  final String city;
  final String adminId;

  const Distribution({
    required this.id,
    required this.city,
    required this.adminId,
  });

  Distribution copyWith({
    String? id,
    String? city,
    String? adminId,
  }) {
    return Distribution(
      id: id ?? this.id,
      city: city ?? this.city,
      adminId: adminId ?? this.adminId,
    );
  }

  factory Distribution.fromJson(Map<String, dynamic> json) {
    return Distribution(
      id: json['id'] ?? '',
      city: json['city'] ?? '',
      adminId: json['adminId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'city': city,
      'adminId': adminId,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Distribution &&
      other.id == id &&
      other.city == city &&
      other.adminId == adminId;
  }

  @override
  int get hashCode => id.hashCode ^ city.hashCode ^ adminId.hashCode;
}