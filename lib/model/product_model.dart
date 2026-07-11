class Product {
  final String id;
  final String adminId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;
  final bool isPending;

  const Product({
    required this.id,
    required this.adminId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl = '',
    this.isAvailable = true,
    this.isPending = false,
  });

  Product copyWith({
    String? id,
    String? adminId,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
    bool? isPending,
  }) {
    return Product(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      isPending: isPending ?? this.isPending,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      adminId: json['adminId'] ?? '',
      categoryId: json['categoryId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      isAvailable: json['isAvailable'] ?? true,
      isPending: json['isPending'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminId': adminId,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'isPending': isPending,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Product &&
      other.id == id &&
      other.adminId == adminId &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.description == description &&
      other.price == price &&
      other.imageUrl == imageUrl &&
      other.isAvailable == isAvailable &&
      other.isPending == isPending;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      adminId.hashCode ^
      categoryId.hashCode ^
      name.hashCode ^
      description.hashCode ^
      price.hashCode ^
      imageUrl.hashCode ^
      isAvailable.hashCode ^
      isPending.hashCode;
  }
}

