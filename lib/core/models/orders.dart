/// Order placed by a customer.
library;

import 'package:doughmate/core/models/order_items.dart';

class Order {
  final String id;
  final String customerId;
  final String status; // Pending | Confirmed | Preparing | Ready | Completed | Cancelled
  final String cancellationStatus; // none | requested | approved | rejected | cancelled_by_owner
  final String? cancellationReason;
  final DateTime pickupDate;
  final String pickupSlotLabel; // e.g., "16:00–16:30"
  final String? specialInstructions;
  final String paymentMethod; // pay_at_bakery | esewa
  final String paymentStatus; // unpaid | paid | pending_verification
  final double subtotalAmount;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem> orderItems; // order items for this order

  Order({
    required this.id,
    required this.customerId,
    required this.status,
    required this.cancellationStatus,
    this.cancellationReason,
    required this.pickupDate,
    required this.pickupSlotLabel,
    this.specialInstructions,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.subtotalAmount,
    required this.totalAmount,
    required this.createdAt,
    required this.updatedAt,
    this.orderItems = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      status: json['status'] as String,
      cancellationStatus: json['cancellation_status'] as String,
      cancellationReason: json['cancellation_reason'] as String?,
      pickupDate: DateTime.parse(json['pickup_date'] as String),
      pickupSlotLabel: json['pickup_slot_label'] as String,
      specialInstructions: json['special_instructions'] as String?,
      paymentMethod: json['payment_method'] as String,
      paymentStatus: json['payment_status'] as String,
      subtotalAmount: (json['subtotal_amount'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      orderItems: (json['order_items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'status': status,
      'cancellation_status': cancellationStatus,
      'cancellation_reason': cancellationReason,
      'pickup_date': pickupDate.toIso8601String(),
      'pickup_slot_label': pickupSlotLabel,
      'special_instructions': specialInstructions,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'subtotal_amount': subtotalAmount,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isPending => status == 'Pending';
  bool get isConfirmed => status == 'Confirmed';
  bool get isPreparing => status == 'Preparing';
  bool get isReady => status == 'Ready';
  bool get isCompleted => status == 'Completed';
  bool get isCancelled => status == 'Cancelled';

  /// Whether the customer can request cancellation for this order.
  bool get canCustomerCancel {
    return status == 'Pending' || status == 'Confirmed';
  }

  /// Whether the owner can cancel this order (any stage prior to completion).
  bool get canOwnerCancel {
    return status != 'Completed' && status != 'Cancelled';
  }
}
