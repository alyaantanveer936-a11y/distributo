class Category {
  final String id;
  final String adminId;
  final String name;
  final bool isPending;

  const Category({
    required this.id,
    required this.adminId,
    required this.name,
    this.isPending = false,
  });

  Category copyWith({
    String? id,
    String? adminId,
    String? name,
    bool? isPending,
  }) {
    return Category(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      name: name ?? this.name,
      isPending: isPending ?? this.isPending,
    );
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      adminId: json['adminId'] ?? '',
      name: json['name'] ?? '',
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminId': adminId,
      'name': name,
      'isPending': isPending,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Category &&
      other.id == id &&
      other.adminId == adminId &&
      other.name == name &&
      other.isPending == isPending;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      adminId.hashCode ^
      name.hashCode ^
      isPending.hashCode;
  }
}
