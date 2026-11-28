import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/cart_provider.dart';

/// Reusable bottom navigation bar for customer screens.
class CustomerBottomNav extends StatelessWidget {
  final int currentIndex;

  const CustomerBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            switch (index) {
              case 0:
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppConstants.customerHome,
                  (route) => false,
                );
                break;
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
