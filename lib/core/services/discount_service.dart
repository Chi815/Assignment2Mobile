import 'package:doughmate/core/services/supabase_service.dart';
import 'package:doughmate/core/models/discounts.dart';
import 'package:doughmate/core/models/products.dart';

class DiscountService {
  final SupabaseService _supabase = SupabaseService();

  Future<List<Discount>> getDiscounts() async {
    final response = await _supabase.client
        .from('discounts')
        .select('*, products(*)')
        .order('created_at', ascending: false);
    return (response as List).map((j) => Discount.fromJson(j)).toList();
  }

  Future<Discount> createDiscount(Map<String, dynamic> data) async {
    final response = await _supabase.client
        .from('discounts')
        .insert(data)
        .select()
        .single();
    return Discount.fromJson(response);
  }

  Future<Discount> updateDiscount(String id, Map<String, dynamic> data) async {
    final response = await _supabase.client
        .from('discounts')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return Discount.fromJson(response);
  }

  Future<void> deleteDiscount(String id) async {
    await _supabase.client.from('discounts').delete().eq('id', id);
  }

  Future<List<Product>> getProductsForDiscount() async {
    final response = await _supabase.client
        .from('products')
        .select()
        .eq('is_active', true)
        .eq('is_available', true);
    return (response as List).map((j) => Product.fromJson(j)).toList();
  }
}
