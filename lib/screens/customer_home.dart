import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/customer_header.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/models/products.dart';
import '../../core/models/discounts.dart';
import '../../core/models/categories.dart';
import '../../core/services/product_service.dart';
import 'package:provider/provider.dart';
import '../../core/providers/cart_provider.dart';

/// Customer home screen – main browsing interface with Supabase data.
class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final ProductService _productService = ProductService();

  List<Product> _allProducts = [];
  List<Category> _categories = [];
  List<Map<String, dynamic>> _deals = [];
  List<Discount> _activeDiscounts = [];

  String _selectedCategoryId = '';
  String? _searchQuery;
  double? _maxBudget;

  bool _isLoading = true;
  String? _error;
  bool _mounted = false;

  @override
  void initState() {
    super.initState();
    _mounted = true;
    _loadData();
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      // If Supabase is not configured, use mock data immediately (no timeout needed)
      if (!ProductService.isSupabaseConfigured) {
        final categories = await _productService.getCategories();
        final products = await _productService.getProducts();
        final deals = await _productService.getEndOfDayDeals();
        final discounts = await _productService.getActiveDiscounts();

        if (_mounted) {
          setState(() {
            _categories = categories;
            _allProducts = products;
            _deals = deals;
            _activeDiscounts = discounts;
            _isLoading = false;
          });
        }
        return;
      }

      // Supabase IS configured - use timeout for safety
      await Future.any([
        Future.wait([
          _loadCategories(),
          _loadProducts(),
          _loadDeals(),
          _loadDiscounts(),
        ]),
        Future.delayed(const Duration(seconds: 5), () {
          if (_mounted) {
            setState(() {
              _isLoading = false;
              if (_error == null) {
                _error = 'Data loading took too long. Using cached data.';
              }
            });
          }
        }),
      ]);

      if (_mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (_mounted) {
        setState(() {
          _error = 'Failed to load data. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadCategories() async {
    final categories = await _productService.getCategories();
    if (_mounted) {
      setState(() {
        _categories = categories;
      });
    }
  }

  Future<void> _loadProducts() async {
    final products = await _productService.getProducts(
      categoryId: _selectedCategoryId.isEmpty ? null : _selectedCategoryId,
      searchQuery: _searchQuery,
      maxBudget: _maxBudget,
    );
    if (_mounted) {
      setState(() {
        _allProducts = products;
      });
    }
  }

  Future<void> _loadDeals() async {
    final deals = await _productService.getEndOfDayDeals();
    if (_mounted) {
      setState(() {
        _deals = deals;
      });
    }
  }

  Future<void> _loadDiscounts() async {
    final discounts = await _productService.getActiveDiscounts();
    if (_mounted) {
      setState(() {
        _activeDiscounts = discounts;
      });
    }
  }

  /// Get products filtered by category, search, and budget.
  List<Product> get _filteredProducts {
    return _allProducts.where((product) {
      if (!product.isActive || !product.isAvailable) return false;
      if (product.stockQuantity <= 0) return false;

      if (_searchQuery != null &&
          _searchQuery!.isNotEmpty &&
          !product.name.toLowerCase().contains(_searchQuery!.toLowerCase())) {
        return false;
      }

      if (_maxBudget != null) {
        final effectivePrice = _productService.getEffectivePrice(
          product,
          _activeDiscounts,
        );
        if (effectivePrice > _maxBudget!) return false;
      }

      return true;
    }).toList();
  }

  List<Product> get _featuredCakes =>
      _allProducts.where((p) => p.isFeaturedCakeToday && p.isAvailable).toList();

  List<Map<String, dynamic>> get _activeDeals {
    return _deals.where((deal) {
      final product = (deal['products'] as Map<String, dynamic>);
      return product['is_active'] == true &&
          product['is_available'] == true &&
          (product['stock_quantity'] as int) > 0;
    }).toList();
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    await _loadData();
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
          onSubmitted: (value) async {
            setState(() {
              _searchQuery = value.trim();
            });
            await _loadProducts();
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                _searchQuery = controller.text.trim();
              });
              await _loadProducts();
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
          onSubmitted: (value) async {
            final budget = double.tryParse(value);
            if (budget != null && budget >= 0) {
              setState(() {
                _maxBudget = budget;
              });
              await _loadProducts();
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () async {
              setState(() {
                _maxBudget = null;
              });
              await _loadProducts();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () async {
              final budget = double.tryParse(controller.text);
              if (budget != null && budget >= 0) {
                setState(() {
                  _maxBudget = budget;
                });
                await _loadProducts();
              }
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          Text(
            _error ?? 'Something went wrong',
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          DoughMateSecondaryButton(
            text: 'Retry',
            onPressed: _refreshData,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search or filters.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          if (_searchQuery != null || _maxBudget != null)
            DoughMateSecondaryButton(
              text: 'Clear Filters',
              onPressed: () async {
                setState(() {
                  _searchQuery = null;
                  _maxBudget = null;
                  _selectedCategoryId = '';
                });
                await _loadProducts();
              },
            ),
        ],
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

  Widget _buildProductGrid(List<Product> products) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final product = products[index];
          final discount = _activeDiscounts.firstWhere(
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
        childCount: products.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    final hasNoResults = _filteredProducts.isEmpty &&
        _featuredCakes.isEmpty &&
        _activeDeals.isEmpty;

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
                Navigator.pushNamed(context, AppConstants.cart);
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
              height: 200,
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
                        final discount = _activeDiscounts.firstWhere(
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
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          child: SizedBox(
                            width: 150,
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
              height: 200,
              child: _activeDeals.isEmpty
                  ? const Center(
                      child: Text(
                        'No active deals.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _activeDeals.length,
                      itemBuilder: (context, index) {
                        final deal = _activeDeals[index];
                        final productData = deal['products'] as Map<String, dynamic>;
                        final product = Product.fromJson({
                          ...productData,
                          'category_id': productData['category_id'],
                        });
                        final discount = Discount.fromJson({
                          ...deal,
                          'product_id': productData['id'],
                          'starts_at': deal['starts_at'],
                          'ends_at': deal['ends_at'],
                        });
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          child: SizedBox(
                            width: 150,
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
          if (hasNoResults)
            SliverFillRemaining(
              child: _buildEmptyState(
                _searchQuery != null || _maxBudget != null
                    ? 'No items match your filters.'
                    : 'No products available.',
              ),
            )
          else
            _buildProductGrid(_filteredProducts),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildCategoriesSection() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length + 1, // +1 for "All"
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = _selectedCategoryId.isEmpty;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FilterChip(
                label: const Text(
                  'All',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) async {
                  setState(() {
                    _selectedCategoryId = '';
                  });
                  await _loadProducts();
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
          }

          final category = _categories[index - 1];
          final isSelected = _selectedCategoryId == category.id;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FilterChip(
              label: Text(
                category.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) async {
                setState(() {
                  _selectedCategoryId = category.id;
                });
                await _loadProducts();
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
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_basket_outlined),
              activeIcon: Icon(Icons.shopping_basket),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        );
      },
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
      height: 60,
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
