import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/providers/cart_provider.dart';
import 'package:provider/provider.dart';

/// Checkout page for order confirmation and pickup scheduling.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  DateTime? _selectedPickupDate;
  String _selectedSlot = '';
  final _instructionsController = TextEditingController();

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Scaffold(
          backgroundColor: AppColors.surfaceBg,
          appBar: AppBar(
            title: const Text('Checkout'),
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
          body: cart.isEmpty
              ? const Center(
                  child: Text('Your cart is empty.'),
                )
              : _buildCheckoutContent(context, cart),
          bottomNavigationBar: _buildPlaceOrderBar(context, cart),
        );
      },
    );
  }

  Widget _buildCheckoutContent(BuildContext context, CartProvider cart) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Order summary
        DoughMateCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...cart.items.map((item) => _buildCartItemRow(item)),
              const Divider(),
              const SizedBox(height: 8),
              _buildSummaryRow('Subtotal', cart.total.toStringAsFixed(0)),
              const SizedBox(height: 8),
              _buildSummaryRow('Total', cart.total.toStringAsFixed(0),
                  isTotal: true),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Pickup scheduling
        const Text(
          'Pickup Schedule',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        DoughMateCard(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.calendar_today,
                  color: AppColors.crustBrown,
                ),
                title: const Text('Pickup Date'),
                subtitle: Text(
                  _selectedPickupDate != null
                      ? '${_selectedPickupDate!.day}/${_selectedPickupDate!.month}/${_selectedPickupDate!.year}'
                      : 'Select date',
                  style: TextStyle(
                    color: _selectedPickupDate != null
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickDate,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.access_time,
                  color: AppColors.crustBrown,
                ),
                title: const Text('Pickup Time Slot'),
                subtitle: Text(
                  _selectedSlot.isNotEmpty
                      ? _selectedSlot
                      : 'Select time slot',
                  style: TextStyle(
                    color: _selectedSlot.isNotEmpty
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _selectedPickupDate != null ? _pickSlot : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Special instructions
        const Text(
          'Special Instructions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Add cake messages, decoration notes, or preferences from existing bakery flavours.',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        DoughMateCard(
          child: TextField(
            controller: _instructionsController,
            maxLines: 3,
            maxLength: AppConstants.specialInstructionsMaxLength,
            decoration: const InputDecoration(
              labelText: 'Special instructions',
              hintText: 'e.g., Happy Birthday message, extra sprinkles...',
            ),
            onChanged: (value) {},
          ),
        ),
        const SizedBox(height: 20),

        // Payment method
        const Text(
          'Payment Method',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        DoughMateCard(
          child: ListTile(
            title: const Text('Pay at Bakery'),
            subtitle: const Text('Pay when you collect your order'),
            leading: const Icon(
              Icons.payment,
              color: AppColors.crustBrown,
            ),
            trailing: const Icon(Icons.check_circle, color: AppColors.crustBrown),
          ),
        ),
      ],
    );
  }

  Widget _buildCartItemRow(CartItem cartItem) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.doughWarm,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Icon(
                Icons.cake_outlined,
                size: 24,
                color: AppColors.crustBrown,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${cartItem.quantity} x Rs. ${cartItem.unitPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Rs. ${cartItem.lineTotal.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.normal,
            color: isTotal
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
        ),
        Text(
          'Rs. $value',
          style: TextStyle(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.normal,
            color: isTotal
                ? AppColors.crustBrown
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year, now.month, now.day + 7),
    );
    if (picked != null) {
      setState(() {
        _selectedPickupDate = picked;
        _selectedSlot = '';
      });
    }
  }

  void _pickSlot() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Time Slot',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ..._generateSlots().map((slot) => ListTile(
              title: Text(slot),
              trailing: _selectedSlot == slot
                  ? const Icon(Icons.check, color: AppColors.crustBrown)
                  : null,
              onTap: () {
                setState(() {
                  _selectedSlot = slot;
                });
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  List<String> _generateSlots() {
    final slots = <String>[];
    for (var h = 9; h < 18; h++) {
      slots.add('${h.toString().padLeft(2, '0')}:00–${(h + 1).toString().padLeft(2, '0')}:00');
      slots.add('${h.toString().padLeft(2, '0')}:30–${(h + 1).toString().padLeft(2, '0')}:30');
    }
    return slots;
  }

  Widget _buildPlaceOrderBar(BuildContext context, CartProvider cart) {
    final canPlaceOrder = _selectedPickupDate != null &&
        _selectedSlot.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.crustBrown.withValues(red: 0.541, green: 0.271, blue: 0.075, alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order Total',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'Rs. ${cart.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: DoughMatePrimaryButton(
                text: 'Place Order',
                onPressed: canPlaceOrder
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Order placed! Status: Pending. Pay at bakery on pickup.',
                            ),
                            backgroundColor: AppColors.leafGreen,
                          ),
                        );
                        cart.clear();
                        Navigator.popUntil(
                          context,
                          (route) => route.isFirst,
                        );
                      }
                    : null,
                isLoading: false,
              ),
            ),
            if (!canPlaceOrder)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Please select pickup date and time slot.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
