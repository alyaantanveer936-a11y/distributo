
import 'order_item_model.dart';

class Order {
  final String id;
  final String adminId;
  final String salesmanId;
  final String shopId;
  final DateTime orderDate;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final String? shopImageUrl;
  final double? latitude;
  final double? longitude;

  const Order({
    required this.id,
    required this.adminId,
    required this.salesmanId,
    required this.shopId,
    required this.orderDate,
    required this.items,
    required this.totalAmount,
    this.status = 'Pending',
    this.shopImageUrl,
    this.latitude,
    this.longitude,
  });

  Order copyWith({
    String? id,
    String? adminId,
    String? salesmanId,
    String? shopId,
    DateTime? orderDate,
    List<OrderItem>? items,
    double? totalAmount,
    String? status,
    String? shopImageUrl,
    double? latitude,
    double? longitude,
  }) {
    return Order(
      id: id ?? this.id,
      adminId: adminId ?? this.adminId,
      salesmanId: salesmanId ?? this.salesmanId,
      shopId: shopId ?? this.shopId,
      orderDate: orderDate ?? this.orderDate,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      shopImageUrl: shopImageUrl ?? this.shopImageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      adminId: json['adminId'] ?? '',
      salesmanId: json['salesmanId'] ?? '',
      shopId: json['shopId'] ?? '',
      orderDate: json['orderDate'] != null 
          ? DateTime.parse(json['orderDate']) 
          : DateTime.now(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'Pending',
      shopImageUrl: json['shopImageUrl'],
      latitude: (json['latitude'] != null) ? (json['latitude'] as num).toDouble() : null,
      longitude: (json['longitude'] != null) ? (json['longitude'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'adminId': adminId,
      'salesmanId': salesmanId,
      'shopId': shopId,
      'orderDate': orderDate.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'shopImageUrl': shopImageUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}