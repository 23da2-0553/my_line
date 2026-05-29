import 'dart:convert';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'signin_screen.dart';
import '../utils/translations.dart';
import 'edit_profile_screen.dart';
import 'my_orders_screen.dart';
import 'payment_method_screen.dart';
import 'shipping_addresses_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'help_support_screen.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showLogoutDialog(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context, listen: false);
    final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(dialogContext).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text("Logout".tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to log out?".tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text("Cancel".tr(context), style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              await authProvider.signOut();
              // Reset navigation to Home (index 0) and clear back stack
              navigationProvider.setIndex(0);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SignInScreen()),
                  (route) => false,
                );
              }
            },
            child: Text("Logout".tr(context), style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AppAuthProvider>(context);
    final userProfile = authProvider.userProfile;
    final String displayName = (userProfile?.displayName.isNotEmpty == true) 
        ? userProfile!.displayName 
        : "User";
    final String email = userProfile?.email ?? authProvider.user?.email ?? "No email available";

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Profile".tr(context),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // User Info Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 37.5,
                    backgroundColor: AppColors.lightGrey,
                    backgroundImage: (userProfile?.photoUrl.isNotEmpty == true)
                        ? (userProfile!.photoUrl.startsWith('data:image')
                            ? MemoryImage(base64Decode(userProfile.photoUrl.split(',').last))
                            : NetworkImage(userProfile.photoUrl) as ImageProvider)
                        : const NetworkImage("https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop") as ImageProvider,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 22, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Menu Items List
            _buildMenuItem(context, Icons.shopping_bag_outlined, "My Orders", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyOrdersScreen()))),
            _buildMenuItem(context, Icons.credit_card_outlined, "Payment Method", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodScreen()))),
            _buildMenuItem(context, Icons.location_on_outlined, "Shipping Addresses", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShippingAddressesScreen()))),
            _buildMenuItem(context, Icons.notifications_none_rounded, "Notifications", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
            _buildMenuItem(context, Icons.settings_outlined, "Settings", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            _buildMenuItem(context, Icons.help_outline_rounded, "Help & Support", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()))),
            
            const SizedBox(height: 40),
            
            Center(
              child: OutlinedButton(
                onPressed: () => _showLogoutDialog(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 40),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
                    const SizedBox(width: 12),
                    Text(
                      "Logout".tr(context),
                      style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(icon, size: 24),
        title: Text(
          title.tr(context),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFFD1D1D1)),
        onTap: onTap,
      ),
    );
  }
}
