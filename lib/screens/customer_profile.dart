import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/customer_bottom_nav.dart';

/// Customer profile page with edit, cart, orders, and logout options.
class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text('Customer Profile'),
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
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DoughMateCard(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.doughWarm,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: AppColors.crustBrown,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Customer Name',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'customer@example.com',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    _buildProfileTile(
                      icon: Icons.person_outline,
                      title: 'Edit Profile',
                      subtitle: 'Display name, profile picture',
                      onTap: () {},
                    ),
                    _buildProfileTile(
                      icon: Icons.shopping_cart_outlined,
                      title: 'Cart',
                      subtitle: 'View and manage your cart',
                      onTap: () => Navigator.pushNamed(context, AppConstants.cart),
                    ),
                    _buildProfileTile(
                      icon: Icons.receipt_long,
                      title: 'My Orders',
                      subtitle: 'Track order status and history',
                      onTap: () => Navigator.pushNamed(context, AppConstants.myOrders),
                    ),
                    _buildProfileTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      subtitle: 'Order status updates',
                      onTap: () {},
                    ),
                    const Divider(),
                    DoughMateSecondaryButton(
                      text: 'Log out',
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppConstants.login,
                          (route) => false,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomerBottomNav(
        currentIndex: 3,
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.crustBrown),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
