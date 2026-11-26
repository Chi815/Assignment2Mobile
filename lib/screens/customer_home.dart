import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart' hide AppCategories;
import '../../core/constants/app_categories.dart';
import '../../core/widgets/customer_header.dart';
import '../../core/widgets/product_card.dart';
import '../../core/models/products.dart';
import '../../core/models/discounts.dart';
import 'package:provider/provider.dart';
import '../../core/providers/cart_provider.dart';

/// Mock products for demo (will be replaced with Supabase data in later phases).
final List<Product> _mockProducts = [
  Product(
    id: 'prod-001',
    categoryId: 'cat-001',
    name: 'Chocolate Cake',
    description: 'Rich chocolate cake with buttercream frosting',
    basePrice: 850,
    stockQuantity: 12,
    isAvailable: true,
    isActive: true,
    isFeaturedCakeToday: true,
    expiryDate: null,
    lowStockThreshold: 5,
    imageUrl: null,
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
  ),
  Product(
    id: 'prod-002',
    categoryId: 'cat-002',
    name: 'Croissant',
    description: 'Buttery flaky croissant',
    basePrice: 120,
    stockQuantity: 25,
    isAvailable: true,
    isActive: true,
    isFeaturedCakeToday: false,
    expiryDate: null,
    lowStockThreshold: 10,
    imageUrl: null,
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
  ),
  Product(
    id: 'prod-003',
    categoryId: 'cat-001',
    name: 'Red Velvet Cake',
    description: 'Classic red velvet with cream cheese frosting',
    basePrice: 950,
    stockQuantity: 8,
    isAvailable: true,
    isActive: true,
    isFeaturedCakeToday: true,
    expiryDate: null,
    lowStockThreshold: 5,
    imageUrl: null,
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
  ),
  Product(
    id: 'prod-004',
    categoryId: 'cat-003',
    name: 'Sourdough Bread',
    description: 'Artisan sourdough loaf',
    basePrice: 200,
    stockQuantity: 3,
    isAvailable: true,
    isActive: true,
    isFeaturedCakeToday: false,
    expiryDate: null,
    lowStockThreshold: 5,
    imageUrl: null,
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
  ),
  Product(
    id: 'prod-005',
    categoryId: 'cat-004',
    name: 'Chocolate Chip Cookies',
    description: 'Freshly baked chocolate chip cookies (pack of 6)',
    basePrice: 180,
    stockQuantity: 0,
    isAvailable: false,
    isActive: true,
    isFeaturedCakeToday: false,
    expiryDate: null,
    lowStockThreshold: 10,
    imageUrl: null,
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
  ),
];

/// Mock discounts for demo.
final List<Discount> _mockDiscounts = [
  Discount(
    id: 'disc-001',
    productId: 'prod-002',
    discountType: 'percentage',
    discountValue: 30,
    computedFinalPrice: 84,
    dealQuantity: 20,
    isEndOfDayDeal: true,
    startsAt: DateTime(2026, 11, 20, 18, 0),
    endsAt: DateTime(2026, 11, 20, 21, 0),
    isActive: true,
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
  ),
];

/// Customer home screen – main browsing interface.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _selectedCategory = 'All';
  String? _searchQuery;
  double? _maxBudget;

  /// Get products filtered by category, search, and budget.
  List<Product> get _filteredProducts {
    return _mockProducts.where((product) {
      // Category filter
      if (_selectedCategory != 'All' &&
          product.name.toLowerCase().contains(_selectedCategory.toLowerCase()) ==
              false) {
        // Simple category matching by name for demo
        // In production, this would filter by category_id
      }

      // Availability filter
      if (!product.isActive || !product.isAvailable) return false;
      if (product.stockQuantity <= 0) return false;

      // Search filter
      if (_searchQuery != null &&
          _searchQuery!.isNotEmpty &&
          !product.name.toLowerCase().contains(_searchQuery!.toLowerCase())) {
        return false;
      }

      // Budget filter (using effective price)
      if (_maxBudget != null) {
        if (product.basePrice > _maxBudget!) return false;
      }

      return true;
    }).toList();
  }

  List<Product> get _featuredCakes =>
      _mockProducts.where((p) => p.isFeaturedCakeToday && p.isAvailable).toList();

  List<Product> get _endOfDayDeals {
    final dealProductIds = _mockDiscounts
        .where((d) => d.isEndOfDayDeal && d.isCurrentlyActive)
        .map((d) => d.productId)
        .toSet();
    return _mockProducts
        .where((p) => dealProductIds.contains(p.id) && p.isAvailable)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header with search and budget filter
          SliverPersistentHeader(
            pinned: true,
            delegate: _CustomerHeaderDelegate(
              title: 'DoughMate',
              onSearchPressed: _showSearchDialog,
              onBudgetPressed: _showBudgetDialog,
              onCartPressed: () {
                // Navigate to cart - handled by bottom nav
              },
              onProfilePressed: () {
                Navigator.pushNamed(context, AppConstants.customerProfile);
              },
            ),
          ),
          // Categories scroll
          SliverToBoxAdapter(
            child: _buildCategoriesSection(),
          ),
          // Available Cakes Today
          SliverToBoxAdapter(
            child: _buildSectionHeader(
              'Available Cakes Today',
              onSeeAll: () {},
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 220,
              child: _featuredCakes.isEmpty
                  ? const Center(
                      child: Text(
                        'No cakes featured today.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _featuredCakes.length,
                      itemBuilder: (context, index) {
                        final product = _featuredCakes[index];
                        final discount = _mockDiscounts.firstWhere(
                          (d) => d.productId == product.id,
                          orElse: () =>
                              Discount(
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
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          child: SizedBox(
                            width: 160,
                            child: ProductCard(
                              product: product,
                              activeDiscount: discount,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppConstants.productDetail,
                                  arguments: product,
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          // End-of-Day Deals
          SliverToBoxAdapter(
            child: _buildSectionHeader(
              'End-of-Day Deals',
              onSeeAll: () {},
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 220,
              child: _endOfDayDeals.isEmpty
                  ? const Center(
                      child: Text(
                        'No active deals.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _endOfDayDeals.length,
                      itemBuilder: (context, index) {
                        final product = _endOfDayDeals[index];
                        final discount = _mockDiscounts.firstWhere(
                          (d) => d.productId == product.id,
                        );
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          child: SizedBox(
                            width: 160,
                            child: ProductCard(
                              product: product,
                              activeDiscount: discount,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppConstants.productDetail,
                                  arguments: product,
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          // Product grid (filtered results)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'All Products',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (_filteredProducts.isEmpty)
                    const Text(
                      'No items match your filters.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final product = _filteredProducts[index];
                final discount = _mockDiscounts.firstWhere(
                  (d) => d.productId == product.id,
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
                return ProductCard(
                  product: product,
                  activeDiscount: discount,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppConstants.productDetail,
                      arguments: product,
                    );
                  },
                );
              },
              childCount: _filteredProducts.length,
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildCategoriesSection() {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: AppCategories.all.length,
        itemBuilder: (context, index) {
          final category = AppCategories.all[index];
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FilterChip(
              label: Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              backgroundColor: Colors.white,
              selectedColor: AppColors.crustBrown,
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: isSelected ? AppColors.crustBrown : AppColors.divider,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: isSelected ? 2 : 0,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, {required VoidCallback onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          TextButton(
            onPressed: onSeeAll,
            child: const Text('See all'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return BottomNavigationBar(
          currentIndex: 0,
          onTap: (index) {
            switch (index) {
              case 0:
                break; // Home
              case 1:
                Navigator.pushNamed(context, AppConstants.cart);
                break;
              case 2:
                Navigator.pushNamed(context, AppConstants.myOrders);
                break;
              case 3:
                Navigator.pushNamed(context, AppConstants.customerProfile);
                break;
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_basket_outlined),
              activeIcon: const Icon(Icons.shopping_basket),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.receipt_long_outlined),
              activeIcon: const Icon(Icons.receipt_long),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        );
      },
    );
  }

  void _showSearchDialog() {
    final controller = TextEditingController(text: _searchQuery);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Products'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search cakes, pastries, breads...',
          ),
          onSubmitted: (value) {
            setState(() {
              _searchQuery = value.trim();
            });
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = controller.text.trim();
              });
              Navigator.pop(context);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showBudgetDialog() {
    final controller = TextEditingController(
      text: _maxBudget?.toStringAsFixed(0) ?? '',
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Maximum Budget (Rs.)'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter max budget',
            prefixText: 'Rs. ',
          ),
          onSubmitted: (value) {
            final budget = double.tryParse(value);
            if (budget != null && budget >= 0) {
              setState(() {
                _maxBudget = budget;
              });
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _maxBudget = null;
              });
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              final budget = double.tryParse(controller.text);
              if (budget != null && budget >= 0) {
                setState(() {
                  _maxBudget = budget;
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}

/// Delegate for the persistent header.
class _CustomerHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onBudgetPressed;
  final VoidCallback? onCartPressed;
  final VoidCallback? onProfilePressed;

  _CustomerHeaderDelegate({
    required this.title,
    this.onSearchPressed,
    this.onBudgetPressed,
    this.onCartPressed,
    this.onProfilePressed,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.surfaceBg,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: CustomerHeader(
        title: title,
        onSearchPressed: onSearchPressed,
        onBudgetPressed: onBudgetPressed,
        onCartPressed: onCartPressed,
        onProfilePressed: onProfilePressed,
      ),
    );
  }

  @override
  double get maxExtent => 60;

  @override
  double get minExtent => 60;

  @override
  bool shouldRebuild(covariant _CustomerHeaderDelegate oldDelegate) {
    return oldDelegate.title != title;
  }
}
