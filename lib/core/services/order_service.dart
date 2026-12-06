import 'package:doughmate/core/services/supabase_service.dart';
import 'package:doughmate/core/models/orders.dart';

class OrderService {
  final SupabaseService _supabase = SupabaseService();

  Future<List<Order>> getOrders({String? status}) async {
    var query = _supabase.client
        .from('orders')
        .select('*, order_items(*, products(*))');

    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List).map((j) => Order.fromJson(j)).toList();
  }

  Future<Order> getOrderById(String orderId) async {
    final response = await _supabase.client
        .from('orders')
        .select('*, order_items(*, products(*))')
        .eq('id', orderId)
        .single();
    return Order.fromJson(response);
  }

  Future<Order> updateOrderStatus(String orderId, String status) async {
    final response = await _supabase.client
        .from('orders')
        .update({'status': status})
        .eq('id', orderId)
        .select()
        .single();
    return Order.fromJson(response);
  }

  Future<Order> updateCancellationStatus(String orderId, String status,
      {String? reason}) async {
    final updateData = {'cancellation_status': status};
    if (reason != null) updateData['cancellation_reason'] = reason;

    final response = await _supabase.client
        .from('orders')
        .update(updateData)
        .eq('id', orderId)
        .select()
        .single();
    return Order.fromJson(response);
  }
}
