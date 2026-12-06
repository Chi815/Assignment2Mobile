import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/models/products.dart';
import '../../core/services/product_service.dart';
import 'package:provider/provider.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/widgets/customer_bottom_nav.dart';

/// Product detail page with image, price, description, and Add to Cart.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  List<Product> _similarProducts = [];
  bool _isLoadingSimilar = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final product = ModalRoute.of(context)!.settings.arguments as Product;
    _loadSimilarProducts(product);
  }

  Future<void> _loadSimilarProducts(Product product) async {
    final service = ProductService();
    final similar = await service.getSimilarProducts(
      productId: product.id,
      categoryId: product.categoryId,
      limit: 4,
    );
    setState(() {
      _similarProducts = similar;
      _isLoadingSimilar = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Product Details'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: AppColors.textPrimary,
            centerTitle: true,
            floating: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          // Product image
          SliverToBoxAdapter(
            child: Container(
              height: 240,
              width: double.infinity,
              color: AppColors.doughWarm,
              child: product.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: product.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) => const Center(
                        child: Icon(
                          Icons.cake_outlined,
                          size: 72,
                          color: AppColors.crustBrown,
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.cake_outlined,
                        size: 72,
                        color: AppColors.crustBrown,
                      ),
                    ),
            ),
          ),
          // Product details
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (product.isFeaturedCakeToday)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.berryAccent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Available Today',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (!product.isAvailable)
                        const Text(
                          'Out of Stock',
                          style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (product.description != null &&
                      product.description!.isNotEmpty) ...[
                    Text(
                      product.description!,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  // Pricing
                  Row(
                    children: [
                      Text(
                        'Rs. ${product.basePrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Availability
                  Row(
                    children: [
                      Icon(
                        product.isAvailable
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: product.isAvailable
                            ? AppColors.leafGreen
                            : AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        product.isAvailable
                            ? 'In Stock (${product.stockQuantity} available)'
                            : 'Currently Unavailable',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: product.isAvailable
                              ? AppColors.textPrimary
                              : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Quantity selector
                  const Text(
                    'Quantity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DoughMateSecondaryButton(
                        text: '-',
                        onPressed: product.isAvailable && _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        isLoading: false,
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 56,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: AppColors.divider,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _quantity.toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DoughMateSecondaryButton(
                        text: '+',
                        onPressed: product.isAvailable &&
                                _quantity < product.stockQuantity
                            ? () => setState(() => _quantity++)
                            : null,
                        isLoading: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Add to Cart
                  SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: DoughMatePrimaryButton(
                      text: product.isAvailable ? 'Add to Cart' : 'Out of Stock',
                      onPressed: product.isAvailable
                          ? () {
                              context.read<CartProvider>().addItem(
                                productId: product.id,
                                name: product.name,
                                categoryName: product.categoryId ?? 'Category',
                                unitPrice: product.basePrice,
                                imageUrl: product.imageUrl,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.name} ($_quantity) added to cart',
                                  ),
                                  backgroundColor: AppColors.leafGreen,
                                ),
                              );
                            }
                          : null,
                      isLoading: false,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          // Similar Products section
          if (!_isLoadingSimilar && _similarProducts.isNotEmpty)
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                'Similar Products',
                onSeeAll: () {},
              ),
            ),
          if (!_isLoadingSimilar && _similarProducts.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 210,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _similarProducts.length,
                  itemBuilder: (context, index) {
                    final similar = _similarProducts[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      child: SizedBox(
                        width: 150,
                        child: _buildSimilarProductCard(similar),
                      ),
                    );
                  },
                ),
              ),
            ),
          if (_isLoadingSimilar)
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 210,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
      bottomNavigationBar: const CustomerBottomNav(
        currentIndex: 0,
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

  Widget _buildSimilarProductCard(Product product) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppConstants.productDetail,
          arguments: product,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            child: SizedBox(
              height: 100,
              width: double.infinity,
              child: product.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: product.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.doughWarm,
                        child: const Icon(
                          Icons.cake_outlined,
                          size: 36,
                          color: AppColors.crustBrown,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.doughWarm,
                        child: const Icon(
                          Icons.cake_outlined,
                          size: 36,
                          color: AppColors.crustBrown,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.doughWarm,
                      child: const Icon(
                        Icons.cake_outlined,
                        size: 36,
                        color: AppColors.crustBrown,
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Rs. ${product.basePrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.crustBrown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
