/// Bakery product.
class Product {
  final String id;
  final String? categoryId;
  final String name;
  final String? description;
  final double basePrice;
  final int stockQuantity;
  final bool isAvailable;
  final bool isActive;
  final bool isFeaturedCakeToday;
  final DateTime? expiryDate;
  final int lowStockThreshold;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    this.categoryId,
    required this.name,
    this.description,
    required this.basePrice,
    required this.stockQuantity,
    required this.isAvailable,
    required this.isActive,
    required this.isFeaturedCakeToday,
    this.expiryDate,
    required this.lowStockThreshold,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String? ?? 'Unknown Product',
      description: json['description'] as String?,
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? false,
      isFeaturedCakeToday: json['is_featured_cake_today'] as bool? ?? false,
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : null,
      lowStockThreshold: (json['low_stock_threshold'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'base_price': basePrice,
      'stock_quantity': stockQuantity,
      'is_available': isAvailable,
      'is_active': isActive,
      'is_featured_cake_today': isFeaturedCakeToday,
      'expiry_date': expiryDate?.toIso8601String(),
      'low_stock_threshold': lowStockThreshold,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isLowStock => stockQuantity <= lowStockThreshold;
  bool get isOutOfStock => stockQuantity <= 0;
}
