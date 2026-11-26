import 'package:flutter/foundation.dart';

/// Represents a product added to the cart.
class CartItem {
  final String productId;
  final String name;
  final String categoryName;
  final double unitPrice;
  final int quantity;
  final String? imageUrl;

  CartItem({
    required this.productId,
    required this.name,
    required this.categoryName,
    required this.unitPrice,
    required this.quantity,
    this.imageUrl,
  });

  double get lineTotal => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      name: name,
      categoryName: categoryName,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl,
    );
  }
}

/// Manages the shopping cart state for the customer app.
class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  /// All items currently in the cart.
  List<CartItem> get items => _items.values.toList();

  /// Total number of items (counting quantity).
  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// Number of distinct products in the cart.
  int get distinctItemCount => _items.length;

  /// Total cart value.
  double get total => _items.values.fold(0, (sum, item) => sum + item.lineTotal);

  /// Whether the cart is empty.
  bool get isEmpty => _items.isEmpty;

  /// Add a product to the cart or increment its quantity.
  void addItem({
    required String productId,
    required String name,
    required String categoryName,
    required double unitPrice,
    String? imageUrl,
  }) {
    if (_items.containsKey(productId)) {
      _items.update(
        productId,
        (existing) => existing.copyWith(quantity: existing.quantity + 1),
      );
    } else {
      _items[productId] = CartItem(
        productId: productId,
        name: name,
        categoryName: categoryName,
        unitPrice: unitPrice,
        quantity: 1,
        imageUrl: imageUrl,
      );
    }
    notifyListeners();
  }

  /// Remove one unit of a product from the cart.
  void removeOne(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existing) => existing.copyWith(quantity: existing.quantity - 1),
      );
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// Remove a product entirely from the cart.
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  /// Update the quantity of a product in the cart.
  void updateQuantity(String productId, int newQuantity) {
    if (!_items.containsKey(productId)) return;

    if (newQuantity <= 0) {
      _items.remove(productId);
    } else {
      _items.update(
        productId,
        (existing) => existing.copyWith(quantity: newQuantity),
      );
    }
    notifyListeners();
  }

  /// Clear the entire cart.
  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// Check if a product is in the cart.
  bool contains(String productId) => _items.containsKey(productId);

  /// Get the quantity of a specific product in the cart.
  int quantityOf(String productId) {
    return _items[productId]?.quantity ?? 0;
  }
}
