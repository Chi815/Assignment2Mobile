import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'app_logo.dart';

/// Customer app header with branding, search, budget filter, cart badge, and profile.
class CustomerHeader extends StatelessWidget {
  final String? title;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onBudgetPressed;
  final VoidCallback? onCartPressed;
  final VoidCallback? onProfilePressed;
  final bool showCartBadge;
  final bool showBackArrow;

  const CustomerHeader({
    super.key,
    this.title,
    this.onSearchPressed,
    this.onBudgetPressed,
    this.onCartPressed,
    this.onProfilePressed,
    this.showCartBadge = true,
    this.showBackArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    final cartItemCount = context.watch<CartProvider>().itemCount;

    return Row(
      children: [
        AppLogo(size: 32, withText: false),
        const SizedBox(width: 12),
        if (title != null) ...[
          Expanded(
            child: Text(
              title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        const Spacer(),
        // Budget filter button
        IconButton(
          icon: const Icon(
            Icons.attach_money_outlined,
            color: AppColors.crustBrown,
          ),
          tooltip: 'Budget filter',
          onPressed: onBudgetPressed,
        ),
        // Search button
        IconButton(
          icon: const Icon(
            Icons.search_outlined,
            color: AppColors.crustBrown,
          ),
          tooltip: 'Search',
          onPressed: onSearchPressed,
        ),
        // Cart button with badge
        Stack(
          children: [
            IconButton(
              icon: const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.crustBrown,
              ),
              tooltip: 'Cart',
              onPressed: onCartPressed,
            ),
            if (showCartBadge && cartItemCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppColors.berryAccent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    cartItemCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        // Profile button
        IconButton(
          icon: const Icon(
            Icons.person_outline,
            color: AppColors.crustBrown,
          ),
          tooltip: 'Profile',
          onPressed: onProfilePressed,
        ),
        // Back arrow
        if (showBackArrow)
          IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.crustBrown,
            ),
            tooltip: 'Back',
            onPressed: () {
              // Find the Navigatior state and pop
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}
