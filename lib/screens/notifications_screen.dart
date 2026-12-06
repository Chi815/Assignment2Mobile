import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/providers/auth_provider.dart';
import 'package:provider/provider.dart';

/// Notifications screen showing order status updates and alerts.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'New Order Placed',
      'body': 'Customer has placed a new order #AB12CD34',
      'time': '2 hours ago',
      'type': 'order_placed',
      'read': false,
    },
    {
      'title': 'Order Ready for Pickup',
      'body': "Customer's order #EF56GH78 is ready for pickup",
      'time': '5 hours ago',
      'type': 'order_ready',
      'read': true,
    },
    {
      'title': 'Order Cancelled',
      'body': 'Order #IJ90KL12 has been cancelled by customer',
      'time': '1 day ago',
      'type': 'order_cancelled',
      'read': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isOwner = context.read<AuthProvider>().isOwner;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
      ),
      body: _notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none,
                      size: 64, color: AppColors.textSecondary),
                  SizedBox(height: 16),
                  Text(
                    'No notifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'You will receive notifications about orders here.',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return DoughMateCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getTypeColor(notification['type'])
                          .withValues(alpha: 0.1),
                      child: Icon(
                        _getTypeIcon(notification['type']),
                        color: _getTypeColor(notification['type']),
                        size: 24,
                      ),
                    ),
                    title: Text(
                      notification['title'],
                      style: TextStyle(
                        fontWeight: notification['read']
                            ? FontWeight.w500
                            : FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          notification['body'],
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notification['time'],
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    trailing: !notification['read']
                        ? Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.crustBrown,
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        notification['read'] = true;
                      });
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: isOwner
          ? BottomNavigationBar(
              currentIndex: 3,
              onTap: (index) {
                switch (index) {
                  case 0:
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppConstants.ownerHome,
                      (route) => false,
                    );
                    break;
                  case 1:
                    Navigator.pushNamed(context, AppConstants.orderManagement);
                    break;
                  case 2:
                    Navigator.pushNamed(context, AppConstants.stockManagement);
                    break;
                  case 3:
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
            )
          : null,
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'order_placed':
        return AppColors.crustBrown;
      case 'order_ready':
        return AppColors.leafGreen;
      case 'order_cancelled':
        return AppColors.error;
      case 'order_confirmed':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'order_placed':
        return Icons.receipt_long;
      case 'order_ready':
        return Icons.local_pizza;
      case 'order_cancelled':
        return Icons.cancel;
      case 'order_confirmed':
        return Icons.check_circle;
      default:
        return Icons.notifications;
    }
  }
}