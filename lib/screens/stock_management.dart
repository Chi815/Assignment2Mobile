import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/product_service.dart';
import '../../core/services/discount_service.dart';
import '../../core/models/products.dart';
import '../../core/models/discounts.dart';

class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  final ProductService _productService = ProductService();
  final DiscountService _discountService = DiscountService();
  List<Product> _products = [];
  List<Discount> _discounts = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0 = Products, 1 = Discounts

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final products = await _productService.getProducts();
      final discounts = await _discountService.getDiscounts();
      if (mounted) {
        setState(() {
          _products = products;
          _discounts = discounts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock Management'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Simple tab toggle (avoids TabBarView inside IndexedStack semantics issue)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ToggleButtons(
              isSelected: [_selectedTab == 0, _selectedTab == 1],
              onPressed: (index) => setState(() => _selectedTab = index),
              children: const [
                Icon(Icons.inventory),
                Icon(Icons.local_offer),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _selectedTab == 0
                    ? _buildProductsTab()
                    : _buildDiscountsTab(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushNamed(context, AppConstants.ownerHome);
              break;
            case 1:
              Navigator.pushNamed(context, AppConstants.orderManagement);
              break;
            case 2:
              break;
            case 3:
              Navigator.pushNamed(context, AppConstants.ownerProfile);
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_outlined),
            activeIcon: Icon(Icons.inventory),
            label: 'Stock',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _products = _products
                          .where((p) =>
                              p.name.toLowerCase().contains(value.toLowerCase()))
                          .toList();
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _addProduct(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: _products.isEmpty
              ? const Center(
                  child: Text(
                    'No products yet. Add your first product.',
                    style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: product.imageUrl != null
                              ? ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: product.imageUrl!,
                                    fit: BoxFit.cover,
                                    width: 50,
                                    height: 50,
                                    placeholder: (context, url) => const Center(
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) => const Icon(
                                      Icons.cake_outlined,
                                      size: 28,
                                    ),
                                  ),
                                )
                              : const Icon(Icons.cake_outlined, size: 28),
                        ),
                        title: Text(
                          product.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rs. ${product.basePrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.crustBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Chip(
                                  label: Text(
                                    'Stock: ${product.stockQuantity}',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  backgroundColor:
                                      (product.stockQuantity <= 0)
                                          ? AppColors.error.withValues(alpha: 0.2)
                                          : (product.stockQuantity <=
                                                  product.lowStockThreshold)
                                              ? AppColors.warning.withValues(alpha: 0.2)
                                              : AppColors.leafGreen.withValues(alpha: 0.2),
                                ),
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(
                                    product.isActive ? 'Active' : 'Inactive',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  backgroundColor: product.isActive
                                      ? AppColors.leafGreen.withValues(alpha: 0.2)
                                      : AppColors.textSecondary.withValues(alpha: 0.2),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: AppColors.crustBrown,
                              ),
                              onPressed: () => _editProduct(product),
                            ),
                            IconButton(
                              icon: Icon(
                                product.isActive
                                    ? Icons.block
                                    : Icons.restore,
                                color: product.isActive
                                    ? AppColors.error
                                    : AppColors.leafGreen,
                              ),
                              onPressed: () => _toggleProduct(
                                  product.id, !product.isActive),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDiscountsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search discounts...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _discounts = _discounts
                          .where((d) =>
                              d.productId.toLowerCase().contains(value.toLowerCase()))
                          .toList();
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _addDiscount(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Deal'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'End-of-Day Deals',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _discounts.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.percent_outlined,
                          size: 64, color: AppColors.textSecondary),
                      SizedBox(height: 16),
                      Text(
                        'No deals yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _discounts.length,
                  itemBuilder: (context, index) {
                    final discount = _discounts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(discount.id.substring(0, 4).toUpperCase(),
                              style: const TextStyle(fontSize: 10)),
                        ),
                        title: Text(
                          _productName(discount.productId),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  '${discount.discountType.toUpperCase()}: ${discount.discountValue}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.crustBrown,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (discount.dealQuantity != null)
                                  Chip(
                                    label: Text(
                                      'Qty: ${discount.dealQuantity}',
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                    backgroundColor: AppColors.crustBrown
                                        .withValues(alpha: 0.2),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.access_time,
                                    size: 14, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  'Ends: ${discount.endsAt.toString().substring(0, 16)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: discount.isActive
                                    ? AppColors.leafGreen.withValues(alpha: 0.2)
                                    : AppColors.textSecondary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                discount.isActive ? 'Active' : 'Inactive',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: discount.isActive
                                      ? AppColors.leafGreen
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: AppColors.error,
                              ),
                              onPressed: () => _deleteDiscount(discount.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _addProduct() async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product add form coming soon')),
      );
    }
  }

  Future<void> _editProduct(Product product) async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edit product coming soon')),
      );
    }
  }

  Future<void> _toggleProduct(String id, bool currentValue) async {
    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product toggle coming soon')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _addDiscount() async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add discount form coming soon')),
      );
    }
  }

  Future<void> _deleteDiscount(String id) async {
    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Delete discount coming soon')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  String _productName(String productId) {
    try {
      return _products.firstWhere((p) => p.id == productId).name;
    } catch (e) {
      return 'Unknown Product';
    }
  }
}