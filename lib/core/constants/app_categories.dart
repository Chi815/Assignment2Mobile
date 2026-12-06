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

  static const Map<String, String> routeNames = {
    'home': '/',
    'productDetail': '/product-detail',
    'cart': '/cart',
    'checkout': '/checkout',
    'myOrders': '/my-orders',
    'customerProfile': '/customer-profile',
    'ownerHome': '/owner-home',
    'orderManagement': '/order-management',
    'stockManagement': '/stock-management',
    'ownerProfile': '/owner-profile',
    'login': '/login',
    'register': '/register',
  };
}