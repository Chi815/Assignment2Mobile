import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:doughmate/core/theme/app_theme.dart';
import 'package:doughmate/core/constants/app_constants.dart';

/// Notification payload types handled by DoughMate.
enum NotificationType {
  orderPlaced,        // Owner: new customer order
  orderConfirmed,     // Customer: order confirmed by owner
  orderPreparing,     // Customer: owner started preparing
  orderReady,         // Customer: order ready for pickup
  orderCompleted,     // Customer: order completed
  orderCancelled,     // Customer: order cancelled
  cancellationUpdate, // Customer/Cancellation status changed
}

/// Parsed notification data from an FCM message.
class DoughMateNotification {
  final NotificationType type;
  final String title;
  final String body;
  final String? orderId;
  final String? orderStatus;
  final String? route;

  DoughMateNotification({
    required this.type,
    required this.title,
    required this.body,
    this.orderId,
    this.orderStatus,
    this.route,
  });
}

/// Handles incoming FCM messages and converts them into app notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// Parse a Firebase RemoteMessage into a DoughMateNotification.
  DoughMateNotification? parseMessage(RemoteMessage message) {
    final data = message.data;
    final notification = message.notification;

    final typeStr = data['type'] ?? data['notification_type'] ?? '';
    final title = notification?.title ?? data['title'] ?? 'DoughMate';
    final body = notification?.body ?? data['body'] ?? '';
    final orderId = data['order_id'];
    final orderStatus = data['status'];
    final route = data['route'];

    final type = _parseType(typeStr);

    return DoughMateNotification(
      type: type,
      title: title,
      body: body,
      orderId: orderId,
      orderStatus: orderStatus,
      route: route,
    );
  }

  NotificationType _parseType(String typeStr) {
    switch (typeStr.toLowerCase()) {
      case 'order_placed':
        return NotificationType.orderPlaced;
      case 'order_confirmed':
        return NotificationType.orderConfirmed;
      case 'order_preparing':
        return NotificationType.orderPreparing;
      case 'order_ready':
        return NotificationType.orderReady;
      case 'order_completed':
        return NotificationType.orderCompleted;
      case 'order_cancelled':
        return NotificationType.orderCancelled;
      case 'cancellation_update':
        return NotificationType.cancellationUpdate;
      default:
        return NotificationType.orderPlaced;
    }
  }

  /// Build a display title for the given notification type.
  String titleForType(NotificationType type) {
    switch (type) {
      case NotificationType.orderPlaced:
        return 'New Order';
      case NotificationType.orderConfirmed:
        return 'Order Confirmed';
      case NotificationType.orderPreparing:
        return 'Order Being Prepared';
      case NotificationType.orderReady:
        return 'Order Ready for Pickup';
      case NotificationType.orderCompleted:
        return 'Order Completed';
      case NotificationType.orderCancelled:
        return 'Order Cancelled';
      case NotificationType.cancellationUpdate:
        return 'Cancellation Update';
    }
  }

  /// Build an icon for the given notification type.
  IconData iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.orderPlaced:
        return Icons.receipt_long;
      case NotificationType.orderConfirmed:
        return Icons.check_circle;
      case NotificationType.orderPreparing:
        return Icons.kitchen;
      case NotificationType.orderReady:
        return Icons.local_pizza;
      case NotificationType.orderCompleted:
        return Icons.done_all;
      case NotificationType.orderCancelled:
        return Icons.cancel;
      case NotificationType.cancellationUpdate:
        return Icons.update;
    }
  }

  /// Color for the notification type badge/chip.
  Color colorForType(NotificationType type) {
    switch (type) {
      case NotificationType.orderPlaced:
        return AppColors.crustBrown;
      case NotificationType.orderConfirmed:
      case NotificationType.orderPreparing:
      case NotificationType.orderReady:
      case NotificationType.orderCompleted:
        return AppColors.leafGreen;
      case NotificationType.orderCancelled:
      case NotificationType.cancellationUpdate:
        return AppColors.error;
    }
  }

  /// Get the route to navigate to when the notification is tapped.
  String? routeForNotification(DoughMateNotification notification) {
    if (notification.route != null && notification.route!.isNotEmpty) {
      return notification.route;
    }
    // Default: customers go to My Orders, owners go to Order Management.
    switch (notification.type) {
      case NotificationType.orderPlaced:
        return AppConstants.orderManagement;
      default:
        return AppConstants.myOrders;
    }
  }
}