import 'package:doughmate/core/services/supabase_service.dart';
import 'package:doughmate/core/models/products.dart';
import 'package:doughmate/core/models/discounts.dart';
import 'package:doughmate/core/models/categories.dart';

/// Service for fetching products, categories, and discounts from Supabase.
class ProductService {
  final SupabaseService _supabase = SupabaseService();

  /// Fetch all active categories ordered by sort_order.
  Future<List<Category>> getCategories() async {
    final response = await _supabase.client
        .from('categories')
        .select()
        .eq('is_active', true)
        .order('sort_order');

    final List<dynamic> data = response;
    return data.map((json) => Category.fromJson(json as Map<String, dynamic>)).toList();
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

    // Filter by budget using effective price (discounted price when active)
    final products = data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();

    if (maxBudget != null) {
      // Fetch active discounts to compute effective prices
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
        return getEffectivePrice(product, activeDiscounts) <= maxBudget;
      }).toList();
    }

    return products;
  }

  /// Fetch featured cakes for today.
  Future<List<Product>> getFeaturedCakesToday() async {
    final response = await _supabase.client
        .from('products')
        .select('*, categories(*)')
        .eq('is_active', true)
        .eq('is_available', true)
        .eq('is_featured_cake_today', true)
        .order('name');

    final List<dynamic> data = response;
    return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// Fetch active end-of-day deals.
  Future<List<Map<String, dynamic>>> getEndOfDayDeals() async {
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
  }

  /// Get similar products in the same category (excluding the current product).
  Future<List<Product>> getSimilarProducts({
    required String productId,
    required String? categoryId,
    int limit = 4,
  }) async {
    if (categoryId == null || categoryId.isEmpty) {
      return [];
    }

    var query = _supabase.client
        .from('products')
        .select('*, categories(*)')
        .eq('category_id', categoryId)
        .eq('is_active', true)
        .eq('is_available', true)
        .neq('id', productId)
        .limit(limit);

    final response = await query;
    final List<dynamic> data = response;
    return data.map((json) => Product.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// Compute effective price for a product considering active discounts.
  double getEffectivePrice(Product product, List<Discount> discounts) {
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
    final now = DateTime.now().toIso8601String();

    final response = await _supabase.client
        .from('discounts')
        .select()
        .eq('is_active', true)
        .lte('starts_at', now)
        .gte('ends_at', now);

    final List<dynamic> data = response;
    return data.map((json) => Discount.fromJson(json as Map<String, dynamic>)).toList();
  }
}
