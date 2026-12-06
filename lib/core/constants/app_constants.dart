/// DoughMate application constants.
class AppConstants {
  // App metadata
  static const String appName = 'DoughMate';
  static const String appVersion = '1.0.0';
  static const String bakeryName = 'DoughMate Bakery';

  // Route names
  static const String splash = '/';
  static const String authWrapper = '/auth-wrapper';
  static const String login = '/login';
  static const String register = '/register';
  static const String customerHome = '/customer-home';
  static const String ownerHome = '/owner-home';
  static const String productDetail = '/product-detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String myOrders = '/my-orders';
  static const String customerProfile = '/customer-profile';
  static const String ownerDashboard = '/owner-dashboard';
  static const String orderManagement = '/order-management';
  static const String stockManagement = '/stock-management';
  static const String discountManagement = '/discount-management';
  static const String ownerProfile = '/owner-profile';
  static const String notifications = '/notifications';

  // User roles
  static const String roleCustomer = 'customer';
  static const String roleOwner = 'owner';

  // Payment methods (v1 default)
  static const String paymentMethodPayAtBakery = 'pay_at_bakery';
  static const String paymentMethodEsewa = 'esewa';

  // Order statuses
  static const String orderStatusPending = 'Pending';
  static const String orderStatusConfirmed = 'Confirmed';
  static const String orderStatusPreparing = 'Preparing';
  static const String orderStatusReady = 'Ready';
  static const String orderStatusCompleted = 'Completed';
  static const String orderStatusCancelled = 'Cancelled';

  // Cancellation statuses
  static const String cancellationNone = 'none';
  static const String cancellationRequested = 'requested';
  static const String cancellationApproved = 'approved';
  static const String cancellationRejected = 'rejected';
  static const String cancellationCancelledByOwner = 'cancelled_by_owner';

  // Payment statuses
  static const String paymentStatusUnpaid = 'unpaid';
  static const String paymentStatusPaid = 'paid';
  static const String paymentStatusPendingVerification = 'pending_verification';

  // Slot durations (minutes)
  static const int slotDuration30 = 30;
  static const int slotDuration60 = 60;

  // Validation limits
  static const int specialInstructionsMaxLength = 250;
  static const int passwordMinLength = 6;
}

/// Default bakery categories used across the app.
class AppCategories {
  static const List<String> all = [
    'All',
    'Cakes',
    'Pastries',
    'Breads',
    'Cookies',
    'Others',
  ];
}
