import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

/// DoughMate app logo / brand mark used in headers and splash screens.
class AppLogo extends StatelessWidget {
  final double size;
  final bool withText;

  const AppLogo({super.key, this.size = 40, this.withText = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.crustBrown,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.crustBrown.withValues(red: 0.541, green: 0.271, blue: 0.075, alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'DM',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        if (withText) ...[
          const SizedBox(width: 10),
          Text(
            AppConstants.appName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ],
    );
  }
}

/// Simple bakery-branded header used on customer screens.
class CustomerHeader extends StatelessWidget {
  final String? title;
  final VoidCallback? onCartPressed;
  final int cartItemCount;
  final VoidCallback? onProfilePressed;

  const CustomerHeader({
    super.key,
    this.title,
    this.onCartPressed,
    this.cartItemCount = 0,
    this.onProfilePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppLogo(size: 32, withText: false),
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
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.crustBrown),
          onPressed: onCartPressed,
        ),
        if (cartItemCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppColors.berryAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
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
        IconButton(
          icon: const Icon(Icons.person_outline, color: AppColors.crustBrown),
          onPressed: onProfilePressed,
        ),
      ],
    );
  }
}
