import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
        child: ClipRect(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Product image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: SizedBox(
                  height: 70,
                  width: double.infinity,
                child: product.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: product.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(
                            Icons.cake_outlined,
                            size: 36,
                            color: AppColors.crustBrown,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.cake_outlined,
                          size: 36,
                          color: AppColors.crustBrown,
                        ),
                      ),
              ),
            ),
            // Product info
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (product.isFeaturedCakeToday)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.berryAccent,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            'Today',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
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
                  const SizedBox(height: 5),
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
                  const SizedBox(height: 3),
                  if (hasDiscount) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Rs. ${_effectivePrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.berryAccent,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Rs. ${product.basePrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.leafGreen.withValues(
                              red: 0.139,
                              green: 0.5,
                              blue: 0.2,
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Text(
                            'Deal',
                            style: TextStyle(
                              color: AppColors.leafGreen,
                              fontSize: 8,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 2),
                  if (product.isLowStock && product.isAvailable)
                    Text(
                      'Only ${product.stockQuantity} left',
                      style: TextStyle(
                        fontSize: 10,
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
    ),
  );
  }
}
