import 'package:doughmate/core/services/supabase_service.dart';
import 'package:doughmate/core/models/products.dart';
import 'package:doughmate/core/models/discounts.dart';
import 'package:doughmate/core/models/categories.dart';
import 'package:doughmate/core/config/app_config.dart';

/// Mock data used when Supabase is not configured.
class _MockData {
  static final List<Category> categories = [
    Category(
      id: 'cat-001', name: 'Cakes', sortOrder: 1, isActive: true,
      createdAt: DateTime(2026, 11, 20),
    ),
    Category(
      id: 'cat-002', name: 'Pastries', sortOrder: 2, isActive: true,
      createdAt: DateTime(2026, 11, 20),
    ),
    Category(
      id: 'cat-003', name: 'Breads', sortOrder: 3, isActive: true,
      createdAt: DateTime(2026, 11, 20),
    ),
    Category(
      id: 'cat-004', name: 'Cookies', sortOrder: 4, isActive: true,
      createdAt: DateTime(2026, 11, 20),
    ),
    Category(
      id: 'cat-005', name: 'Others', sortOrder: 5, isActive: true,
      createdAt: DateTime(2026, 11, 20),
    ),
  ];

  static final List<Product> products = [
    Product(
      id: 'prod-001', categoryId: 'cat-001',
      name: 'Chocolate Cake',
      description: 'Rich chocolate cake with buttercream frosting',
      basePrice: 850, stockQuantity: 12, isAvailable: true, isActive: true,
      isFeaturedCakeToday: true, expiryDate: null, lowStockThreshold: 5,
      imageUrl: null,
      createdAt: DateTime(2026, 11, 20), updatedAt: DateTime(2026, 11, 20),
    ),
    Product(
      id: 'prod-002', categoryId: 'cat-002',
      name: 'Croissant',
      description: 'Buttery flaky croissant',
      basePrice: 120, stockQuantity: 25, isAvailable: true, isActive: true,
      isFeaturedCakeToday: false, expiryDate: null, lowStockThreshold: 10,
      imageUrl: null,
      createdAt: DateTime(2026, 11, 20), updatedAt: DateTime(2026, 11, 20),
    ),
    Product(
      id: 'prod-003', categoryId: 'cat-001',
      name: 'Red Velvet Cake',
      description: 'Classic red velvet with cream cheese frosting',
      basePrice: 950, stockQuantity: 8, isAvailable: true, isActive: true,
      isFeaturedCakeToday: true, expiryDate: null, lowStockThreshold: 5,
      imageUrl: null,
      createdAt: DateTime(2026, 11, 20), updatedAt: DateTime(2026, 11, 20),
    ),
    Product(
      id: 'prod-004', categoryId: 'cat-003',
      name: 'Sourdough Bread',
      description: 'Artisan sourdough loaf',
      basePrice: 200, stockQuantity: 3, isAvailable: true, isActive: true,
      isFeaturedCakeToday: false, expiryDate: null, lowStockThreshold: 5,
      imageUrl: null,
      createdAt: DateTime(2026, 11, 20), updatedAt: DateTime(2026, 11, 20),
    ),
    Product(
      id: 'prod-005', categoryId: 'cat-004',
      name: 'Chocolate Chip Cookies',
      description: 'Freshly baked chocolate chip cookies (pack of 6)',
      basePrice: 180, stockQuantity: 0, isAvailable: false, isActive: true,
      isFeaturedCakeToday: false, expiryDate: null, lowStockThreshold: 10,
      imageUrl: null,
      createdAt: DateTime(2026, 11, 20), updatedAt: DateTime(2026, 11, 20),
    ),
  ];

  static final List<Discount> discounts = [
    Discount(
      id: 'disc-001', productId: 'prod-002',
      discountType: 'percentage', discountValue: 30,
      computedFinalPrice: 84, dealQuantity: 20,
      isEndOfDayDeal: true,
      startsAt: DateTime(2026, 11, 26, 18, 0),
      endsAt: DateTime(2026, 11, 26, 21, 0),
      isActive: true,
      createdAt: DateTime(2026, 11, 20), updatedAt: DateTime(2026, 11, 20),
    ),
  ];

  static final List<Map<String, dynamic>> deals = [
    {
      'id': 'disc-001',
      'product_id': 'prod-002',
      'discount_type': 'percentage',
      'discount_value': 30,
      'computed_final_price': 84,
      'deal_quantity': 20,
      'is_end_of_day_deal': true,
      'is_active': true,
      'starts_at': '2026-11-26T18:00:00.000Z',
      'ends_at': '2026-11-26T21:00:00.000Z',
      'products': products[1].toJson(),
    },
  ];

  static bool get isSupabaseConfigured {
    final url = AppConfig.supabaseUrl;
    final anonKey = AppConfig.supabaseAnonKey;
    return url.contains('your-project-ref') == false &&
        anonKey.contains('your-supabase-anon-key') == false &&
        url.isNotEmpty &&
        anonKey.isNotEmpty;
  }
}

/// Service for fetching products, categories, and discounts from Supabase.
/// Falls back to mock data when Supabase is not configured.
class ProductService {
  final SupabaseService _supabase = SupabaseService();

  /// Whether Supabase is configured with real credentials (not placeholders).
  static bool get isSupabaseConfigured => _MockData.isSupabaseConfigured;

  /// Fetch all active categories ordered by sort_order.
  Future<List<Category>> getCategories() async {
    if (!_MockData.isSupabaseConfigured) {
      return _MockData.categories;
    }

    try {
      final response = await _supabase.client
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('sort_order');

      final List<dynamic> data = response;
      return data.map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return _MockData.categories;
    }
  }

  /// Fetch products with optional filtering.
  ///
  /// [categoryId] – filter by category (null = all)
  /// [searchQuery] – search by product name (case-insensitive)
  /// [maxBudget] – maximum effective price filter
  /// [includeInactive] – whether to include inactive/unavailable products
  Future<List<Product>> getProducts({
    String? categoryId,
    String? searchQuery,
    double? maxBudget,
    bool includeInactive = false,
  }) async {
    if (!_MockData.isSupabaseConfigured) {
      var filtered = _MockData.products.where((p) {
        if (!includeInactive && (!p.isActive || !p.isAvailable)) return false;
        if (categoryId != null && categoryId.isNotEmpty &&
            p.categoryId != categoryId) return false;
        if (searchQuery != null && searchQuery.isNotEmpty &&
            !p.name.toLowerCase().contains(searchQuery.toLowerCase())) return false;
        return true;
      }).toList();

      if (maxBudget != null) {
        final activeDiscounts = _MockData.discounts;
        filtered = filtered.where((p) {
          return (getEffectivePrice(p, activeDiscounts) ?? 0) <= maxBudget;
        }).toList();
      }

      return filtered;
    }

    try {
      var query = _supabase.client.from('products').select('*, categories(*)');

      if (!includeInactive) {
        query = query.eq('is_active', true).eq('is_available', true);
      }

      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('name', '%$searchQuery%');
      }

      final response = await query.order('name');
      final List<dynamic> data = response;
      final products = data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();

      if (maxBudget != null) {
        final now = DateTime.now().toIso8601String();
        final discountResponse = await _supabase.client
            .from('discounts')
            .select()
            .eq('is_active', true)
            .lte('starts_at', now)
            .gte('ends_at', now);
        final List<dynamic> discountData = discountResponse;
        final activeDiscounts = discountData
            .map((json) => Discount.fromJson(json as Map<String, dynamic>))
            .toList();

        return products.where((product) {
          return (getEffectivePrice(product, activeDiscounts) ?? 0) <= maxBudget;
        }).toList();
      }

      return products;
    } catch (e) {
      return _MockData.products;
    }
  }

  /// Fetch featured cakes for today.
  Future<List<Product>> getFeaturedCakesToday() async {
    if (!_MockData.isSupabaseConfigured) {
      return _MockData.products
          .where((p) => p.isFeaturedCakeToday && p.isAvailable)
          .toList();
    }

    try {
      final response = await _supabase.client
          .from('products')
          .select('*, categories(*)')
          .eq('is_active', true)
          .eq('is_available', true)
          .eq('is_featured_cake_today', true)
          .order('name');

      final List<dynamic> data = response;
      return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return _MockData.products
          .where((p) => p.isFeaturedCakeToday && p.isAvailable)
          .toList();
    }
  }

  /// Fetch active end-of-day deals.
  Future<List<Map<String, dynamic>>> getEndOfDayDeals() async {
    if (!_MockData.isSupabaseConfigured) {
      return _MockData.deals;
    }

    try {
      final now = DateTime.now().toIso8601String();

      final response = await _supabase.client
          .from('discounts')
          .select('*, products(*, categories(*))')
          .eq('is_end_of_day_deal', true)
          .eq('is_active', true)
          .lte('starts_at', now)
          .gte('ends_at', now)
          .gt('deal_quantity', 0)
          .order('computed_final_price');

      final List<dynamic> data = response;
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      return _MockData.deals;
    }
  }

  /// Get similar products in the same category (excluding the current product).
  Future<List<Product>> getSimilarProducts({
    required String productId,
    required String? categoryId,
    int limit = 4,
  }) async {
    if (!_MockData.isSupabaseConfigured) {
      if (categoryId == null || categoryId.isEmpty) {
        return [];
      }
      return _MockData.products
          .where((p) => p.categoryId == categoryId && p.id != productId)
          .take(limit)
          .toList();
    }

    try {
      var query = _supabase.client
          .from('products')
          .select('*, categories(*)')
          .eq('category_id', categoryId!)
          .eq('is_active', true)
          .eq('is_available', true)
          .neq('id', productId)
          .limit(limit);

      final response = await query;
      final List<dynamic> data = response;
      return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Compute effective price for a product considering active discounts.
  double? getEffectivePrice(Product product, List<Discount> discounts) {
    final activeDiscount = discounts.firstWhere(
      (d) => d.productId == product.id && d.isCurrentlyActive,
      orElse: () => Discount(
        id: '',
        productId: '',
        discountType: 'percentage',
        discountValue: 0,
        computedFinalPrice: 0,
        isEndOfDayDeal: false,
        startsAt: DateTime.now(),
        endsAt: DateTime.now(),
        isActive: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    if (activeDiscount.isCurrentlyActive) {
      return activeDiscount.computedFinalPrice;
    }
    return product.basePrice;
  }

  /// Fetch all active discounts.
  Future<List<Discount>> getActiveDiscounts() async {
    if (!_MockData.isSupabaseConfigured) {
      return _MockData.discounts;
    }

    try {
      final now = DateTime.now().toIso8601String();

      final response = await _supabase.client
          .from('discounts')
          .select()
          .eq('is_active', true)
          .lte('starts_at', now)
          .gte('ends_at', now);

      final List<dynamic> data = response;
      return data.map((json) => Discount.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return _MockData.discounts;
    }
  }
}
