/// Discount or End-of-Day Deal for a product.
class Discount {
  final String id;
  final String productId;
  final String discountType; // 'percentage' | 'fixed_price'
  final double discountValue;
  final double computedFinalPrice;
  final int? dealQuantity;
  final bool isEndOfDayDeal;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Discount({
    required this.id,
    required this.productId,
    required this.discountType,
    required this.discountValue,
    required this.computedFinalPrice,
    this.dealQuantity,
    required this.isEndOfDayDeal,
    required this.startsAt,
    required this.endsAt,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Discount.fromJson(Map<String, dynamic> json) {
    return Discount(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      discountType: json['discount_type'] as String,
      discountValue: (json['discount_value'] as num).toDouble(),
      computedFinalPrice: (json['computed_final_price'] as num).toDouble(),
      dealQuantity: json['deal_quantity'] != null
          ? (json['deal_quantity'] as num).toInt()
          : null,
      isEndOfDayDeal: json['is_end_of_day_deal'] as bool,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'discount_type': discountType,
      'discount_value': discountValue,
      'computed_final_price': computedFinalPrice,
      'deal_quantity': dealQuantity,
      'is_end_of_day_deal': isEndOfDayDeal,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt.toIso8601String(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Whether this discount is currently active and within its time window.
  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(startsAt) &&
        now.isBefore(endsAt) &&
        (dealQuantity == null || dealQuantity! > 0);
  }

  /// Whether this is an end-of-day deal that is currently active.
  bool get isActiveEndOfDayDeal => isEndOfDayDeal && isCurrentlyActive;
}
