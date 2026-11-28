import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/customer_bottom_nav.dart';

/// My Orders page showing order history with status tracking.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBg,
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: _buildOrdersList(),
      bottomNavigationBar: const CustomerBottomNav(
        currentIndex: 2,
      ),
    );
  }

  Widget _buildOrdersList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _mockOrders.length,
      itemBuilder: (context, index) {
        final order = _mockOrders[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DoughMateCard(
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${order['id']}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  StatusBadge(
                    label: order['status'],
                    backgroundColor: _statusColor(order['status']),
                    textColor: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order['pickupDate'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.access_time,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order['pickupSlot'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${order['itemCount']} items',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Rs. ${order['total']}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.crustBrown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (order['canCancel'] == true)
                DoughMateSecondaryButton(
                  text: 'Request Cancellation',
                  onPressed: () {},
                ),
            ],
          ),
        ),
      );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return AppColors.warning;
      case 'Confirmed':
        return AppColors.crustBrown;
      case 'Preparing':
        return AppColors.info;
      case 'Ready':
        return AppColors.leafGreen;
      case 'Completed':
        return AppColors.leafGreen;
      case 'Cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}

/// Mock orders for demo.
final List<Map<String, dynamic>> _mockOrders = [
  {
    'id': 'DM-001',
    'status': 'Ready',
    'pickupDate': '26 Nov 2026',
    'pickupSlot': '16:00–16:30',
    'itemCount': 3,
    'total': '1,170',
    'canCancel': false,
  },
  {
    'id': 'DM-002',
    'status': 'Preparing',
    'pickupDate': '27 Nov 2026',
    'pickupSlot': '10:00–10:30',
    'itemCount': 2,
    'total': '1,700',
    'canCancel': true,
  },
  {
    'id': 'DM-003',
    'status': 'Completed',
    'pickupDate': '25 Nov 2026',
    'pickupSlot': '14:00–14:30',
    'itemCount': 1,
    'total': '850',
    'canCancel': false,
  },
];
