import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/constants/app_constants.dart';
import '../core/services/product_service.dart';
import '../core/services/order_service.dart';
import '../core/services/storage_service.dart';
import '../core/providers/auth_provider.dart';

/// Bakery Owner shell – the main owner interface with bottom navigation.
class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Show back arrow only on Dashboard (index 0) - no back needed there
    // Orders/Stock/Profile are separate routes with their own nav bars

    return Scaffold(
      appBar: AppBar(
        title: const Text('DoughMate Owner'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
      ),
      body: _buildPage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          switch (index) {
            case 0:
              setState(() => _selectedIndex = 0);
              break;
            case 1:
              Navigator.pushNamed(context, AppConstants.orderManagement);
              break;
            case 2:
              Navigator.pushNamed(context, AppConstants.stockManagement);
              break;
            case 3:
              Navigator.pushNamed(context, AppConstants.ownerProfile);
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
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildPage() {
    // Only the dashboard is shown inline; Orders/Stock/Profile are separate routes
    return _DashboardPage();
  }
}

// ============================================================================
// DASHBOARD PAGE (Phase 8)
// ============================================================================

class _DashboardPage extends StatefulWidget {
  const _DashboardPage();

  @override
  State<_DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<_DashboardPage> {
  final ProductService _productService = ProductService();
  final OrderService _orderService = OrderService();

  int _todayOrders = 0;
  int _activeProducts = 0;
  int _nearExpiryItems = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final today = DateTime.now();

      final orders = await _orderService.getOrders();
      final products = await _productService.getProducts();

      if (!mounted) return;

      setState(() {
        _todayOrders = orders.where((o) {
          final orderDate = o.createdAt;
          return orderDate.year == today.year &&
              orderDate.month == today.month &&
              orderDate.day == today.day;
        }).length;
        _activeProducts = products.where((p) => p.isActive && p.isAvailable).length;
        _nearExpiryItems = products.where((p) {
          if (p.expiryDate == null) return false;
          final diff = p.expiryDate!.difference(today).inDays;
          return diff >= 0 && diff <= 3;
        }).length;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: DoughMateCard(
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
            // Stat cards row
            Row(
              children: [
                _buildStatCard(
                  'Today\'s Orders',
                  _todayOrders.toString(),
                  Icons.receipt_long,
                  AppColors.crustBrown,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'Active Products',
                  _activeProducts.toString(),
                  Icons.inventory,
                  AppColors.leafGreen,
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'Near Expiry',
                  _nearExpiryItems.toString(),
                  Icons.access_time,
                  AppColors.warning,
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            DoughMateSecondaryButton(
              text: 'View Orders',
              onPressed: () =>
                  Navigator.pushNamed(context, AppConstants.orderManagement),
            ),
            const SizedBox(height: 12),
            DoughMateSecondaryButton(
              text: 'Manage Stock',
              onPressed: () =>
                  Navigator.pushNamed(context, AppConstants.stockManagement),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Icon(icon, size: 20, color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE PAGE (Phase 10) - used as a route
// ============================================================================

class OwnerProfilePage extends StatefulWidget {
  const OwnerProfilePage({super.key});

  @override
  State<OwnerProfilePage> createState() => _OwnerProfilePageState();
}

class _OwnerProfilePageState extends State<OwnerProfilePage> {
  final _displayNameController = TextEditingController();
  final _bakeryNameController = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;
  String? _profileImageUrl;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final auth = context.read<AuthProvider>();
    final profile = auth.profile;
    if (!mounted) return;
    setState(() {
      _displayNameController.text = profile?.displayName ?? '';
      _bakeryNameController.text = profile?.bakeryName ?? '';
      _profileImageUrl = profile?.avatarUrl;
    });
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (pickedFile == null) return;

      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      final bytes = await pickedFile.readAsBytes();
      final profileId = auth.profile?.id;

      if (profileId == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile not found. Please sign in again.')),
        );
        return;
      }

      setState(() => _isUploadingImage = true);

      try {
        final storage = StorageService();
        final imageUrl = await storage.uploadProfileImage(
          imageBytes: bytes,
          originalFileName: pickedFile.name,
          profileId: profileId,
        );

        if (!mounted) return;
        setState(() {
          _profileImageUrl = imageUrl;
          _isUploadingImage = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() => _isUploadingImage = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image pick failed: $e')),
      );
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    // TODO: Call Supabase to update profile with displayName, bakeryName, avatarUrl
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _isEditing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully')),
    );
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bakeryNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
      ),
      body: DoughMateCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            // Profile image with upload
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.doughWarm,
                    backgroundImage: _profileImageUrl != null
                        ? CachedNetworkImageProvider(_profileImageUrl!)
                        : null,
                    child: _profileImageUrl == null
                        ? const Icon(
                            Icons.storefront_outlined,
                            size: 40,
                            color: AppColors.crustBrown,
                          )
                        : null,
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.crustBrown,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: _isUploadingImage
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  size: 20,
                                  color: Colors.white,
                                ),
                          onPressed: _isUploadingImage ? null : _pickAndUploadImage,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildEditableField(
              label: 'Display Name',
              hint: 'Enter your name',
              controller: _displayNameController,
              enabled: _isEditing,
            ),
            const SizedBox(height: 16),
            _buildEditableField(
              label: 'Bakery Name',
              hint: 'Enter bakery name',
              controller: _bakeryNameController,
              enabled: _isEditing,
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            // Notifications button
            DoughMateSecondaryButton(
              text: 'Notifications',
              onPressed: () {
                Navigator.pushNamed(context, AppConstants.notifications);
              },
            ),
            const SizedBox(height: 12),
            if (_isEditing) ...[
              DoughMatePrimaryButton(
                text: _isSaving ? 'Saving...' : 'Save Changes',
                onPressed: _isSaving ? null : _saveProfile,
              ),
              const SizedBox(height: 12),
              DoughMateSecondaryButton(
                text: 'Cancel',
                onPressed: () {
                  setState(() => _isEditing = false);
                },
              ),
            ] else ...[
              DoughMateSecondaryButton(
                text: 'Edit Profile',
                onPressed: () => setState(() => _isEditing = true),
              ),
            ],
            const SizedBox(height: 16),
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
      bottomNavigationBar: BottomNavigationBar(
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
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool enabled,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: enabled ? Colors.white : AppColors.surfaceBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: enabled ? AppColors.crustBrown : AppColors.divider,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: enabled ? AppColors.crustBrown : AppColors.divider,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.crustBrown, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}