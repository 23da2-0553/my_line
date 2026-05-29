import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'wishlist_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import '../utils/app_theme.dart';
import '../providers/navigation_provider.dart';

class MainNavScreen extends StatelessWidget {
  const MainNavScreen({super.key});

  final List<Widget> _screens = const [
    HomeScreen(),
    WishlistScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationProvider>(
      builder: (context, nav, child) {
        return Scaffold(
          body: IndexedStack(
            index: nav.currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BottomNavigationBar(
                currentIndex: nav.currentIndex,
                onTap: (index) => nav.setIndex(index),
                backgroundColor: AppColors.black,
                selectedItemColor: AppColors.white,
                unselectedItemColor: AppColors.white.withValues(alpha: 0.4),
                showSelectedLabels: false,
                showUnselectedLabels: false,
                type: BottomNavigationBarType.fixed,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
                  BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: "Wishlist"),
                  BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_rounded), label: "Cart"),
                  BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
