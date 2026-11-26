import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/models/products.dart';
import '../../core/models/discounts.dart';

/// Product card displayed in listings and home sections.
class ProductCard extends StatelessWidget {
  final Product product;
  final Discount? activeDiscount;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.activeDiscount,
    required this.onTap,
  });

  /// Effective price considering active discount.
  double get _effectivePrice {
    if (activeDiscount != null && activeDiscount!.isCurrentlyActive) {
      return activeDiscount!.computedFinalPrice;
    }
    return product.basePrice;
  }

  @override
  Widget build(BuildContext context) {
    final hasDiscount =
        activeDiscount != null && activeDiscount!.isCurrentlyActive;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: DoughMateCard(
        padding: EdgeInsets.zero,
        bordered: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Container(
                height: 140,
                width: double.infinity,
                color: AppColors.doughWarm,
                child: product.imageUrl != null
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Center(
                          child: Icon(
                            Icons.cake_outlined,
                            size: 48,
                            color: AppColors.crustBrown,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.cake_outlined,
                          size: 48,
                          color: AppColors.crustBrown,
                        ),
                      ),
              ),
            ),
            // Product info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (product.isFeaturedCakeToday)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.berryAccent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Today',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (!product.isAvailable)
                        StatusBadge(
                          label: 'Out of Stock',
                          backgroundColor: AppColors.error,
                          textColor: Colors.white,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  if (hasDiscount) ...[
                    Row(
                      children: [
                        Text(
                          'Rs. ${_effectivePrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.berryAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rs. ${product.basePrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.leafGreen.withValues(red: 0.139, green: 0.5, blue: 0.2, alpha: 0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            'Deal',
                            style: TextStyle(
                              color: AppColors.leafGreen,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      'Rs. ${product.basePrice.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  if (product.isLowStock && product.isAvailable)
                    Text(
                      'Only ${product.stockQuantity} left',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
