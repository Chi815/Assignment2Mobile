import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/constants/app_constants.dart';

/// Bakery Owner shell – the main owner interface with bottom navigation.
class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  int _selectedIndex = 0;

  void _navigateToDashboard() {
    setState(() => _selectedIndex = 0);
  }

  void _navigateToOrders() {
    setState(() => _selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    // Show back arrow only on Orders (index 1) and Stock (index 2) pages
    final showBackArrow = _selectedIndex == 1 || _selectedIndex == 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DoughMate Owner'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
        // Back arrow on the LEFT (leading) for Orders and Stock only
        leading: showBackArrow
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _navigateToDashboard,
              )
            : null,
        // No actions (no duplicate arrow on right side)
        actions: null,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _DashboardPage(onViewOrders: _navigateToOrders),
          _OrdersPage(),
          _StockPage(),
          _ProfilePage(onViewOrders: _navigateToOrders),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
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
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Placeholder pages – to be expanded in Phases 8–10.
class _DashboardPage extends StatelessWidget {
  final VoidCallback onViewOrders;

  const _DashboardPage({required this.onViewOrders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DoughMateCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Bakery Dashboard",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Today's Orders: 0",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Active Products: 0',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Near-Expiry Items: 0',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            DoughMateSecondaryButton(
              text: 'View Orders',
              onPressed: onViewOrders,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersPage extends StatelessWidget {
  const _OrdersPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DoughMateCard(
        padding: const EdgeInsets.all(20),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 64, color: AppColors.textSecondary),
              SizedBox(height: 16),
              Text(
                'No orders yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Orders will appear here when customers place them.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StockPage extends StatelessWidget {
  const _StockPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DoughMateCard(
        padding: const EdgeInsets.all(20),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inventory_outlined,
                  size: 64, color: AppColors.textSecondary),
              SizedBox(height: 16),
              Text(
                'No products yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Add products to manage stock and expiry dates.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  final VoidCallback onViewOrders;

  const _ProfilePage({required this.onViewOrders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DoughMateCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Owner Profile',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            const ListTile(
              leading: Icon(Icons.storefront_outlined, color: AppColors.crustBrown),
              title: Text('Edit Bakery Profile'),
              subtitle: Text('Bakery name, display name, profile picture'),
            ),
            const Divider(),
            DoughMateSecondaryButton(
              text: 'View Orders',
              onPressed: onViewOrders,
            ),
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
          ],
        ),
      ),
    );
  }
}
