/// Snapshot of a product within an order (preserved for historical accuracy).
class OrderItem {
  final String id;
  final String orderId;
  final String? productId;
  final String productNameSnapshot;
  final String categoryNameSnapshot;
  final double unitPriceSnapshot;
  final int quantity;
  final double lineTotal;
  final DateTime createdAt;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    required this.productNameSnapshot,
    required this.categoryNameSnapshot,
    required this.unitPriceSnapshot,
    required this.quantity,
    required this.lineTotal,
    required this.createdAt,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      productId: json['product_id'] as String?,
      productNameSnapshot: json['product_name_snapshot'] as String,
      categoryNameSnapshot: json['category_name_snapshot'] as String,
      unitPriceSnapshot: (json['unit_price_snapshot'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      lineTotal: (json['line_total'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name_snapshot': productNameSnapshot,
      'category_name_snapshot': categoryNameSnapshot,
      'unit_price_snapshot': unitPriceSnapshot,
      'quantity': quantity,
      'line_total': lineTotal,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
