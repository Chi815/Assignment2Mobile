import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/customer_bottom_nav.dart';
import '../../core/services/storage_service.dart';
import '../../core/providers/auth_provider.dart';

/// Customer profile page with edit, cart, orders, and logout options.
class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final _displayNameController = TextEditingController();
  bool _isEditing = false;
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
    // TODO: Call Supabase to update profile with displayName and avatarUrl
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _isEditing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved successfully')),
    );
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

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
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DoughMateCard(
                child: Column(
                  children: [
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
                                    Icons.person,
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
                    Text(
                      _displayNameController.text.isNotEmpty
                          ? _displayNameController.text
                          : 'Customer Name',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.read<AuthProvider>().profile?.email ?? 'customer@example.com',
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
                      onTap: () => setState(() => _isEditing = true),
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
                    if (_isEditing) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 16),
                          TextField(
                            controller: _displayNameController,
                            decoration: InputDecoration(
                              hintText: 'Enter your display name',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: AppColors.crustBrown,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          DoughMatePrimaryButton(
                            text: 'Save Changes',
                            onPressed: _saveProfile,
                          ),
                          const SizedBox(height: 12),
                          DoughMateSecondaryButton(
                            text: 'Cancel',
                            onPressed: () => setState(() => _isEditing = false),
                          ),
                        ],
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