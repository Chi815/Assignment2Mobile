import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/models/products.dart';
import 'package:provider/provider.dart';
import '../../core/providers/cart_provider.dart';

/// Product detail page with image, price, description, and Add to Cart.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;
    final hasDiscount = product.basePrice > 0; // placeholder for demo

    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      body: CustomScrollView(
        slivers: [
          // Product image
          SliverToBoxAdapter(
            child: Container(
              height: 280,
              width: double.infinity,
              color: AppColors.doughWarm,
              child: product.imageUrl != null
                  ? Image.network(
                      product.imageUrl!,
                      fit: BoxFit.cover,
                    )
                  : const Center(
                      child: Icon(
                        Icons.cake_outlined,
                        size: 80,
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
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (product.description != null) ...[
                    Text(
                      product.description!,
                      style: const TextStyle(
                        fontSize: 16,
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
                      if (hasDiscount) ...[
                        const SizedBox(width: 12),
                        Text(
                          'Rs. ${(product.basePrice * 0.7).toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.berryAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rs. ${product.basePrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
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
                        width: 60,
                        height: 48,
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
                            fontSize: 18,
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
                      text: 'Add to Cart',
                      onPressed: product.isAvailable
                          ? () {
                              context.read<CartProvider>().addItem(
                                productId: product.id,
                                name: product.name,
                                categoryName: 'Category',
                                unitPrice: product.basePrice,
                                imageUrl: product.imageUrl,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.name} added to cart',
                                  ),
                                  backgroundColor: AppColors.leafGreen,
                                ),
                              );
                            }
                          : null,
                      isLoading: false,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
