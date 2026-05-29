import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/auth_provider.dart';
import '../providers/app_preferences_provider.dart';
import '../providers/navigation_provider.dart';
import 'main_nav_screen.dart';
import 'splash_screen.dart';

class InitialSplashScreen extends StatefulWidget {
  const InitialSplashScreen({super.key});

  @override
  State<InitialSplashScreen> createState() => _InitialSplashScreenState();
}

class _InitialSplashScreenState extends State<InitialSplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _showBiometricLock = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack)),
    );

    _controller.forward();

    // Check user authentication state and route accordingly
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      _checkAuthAndNavigate();
    });
  }

  Future<void> _checkAuthAndNavigate() async {
    final auth = Provider.of<AppAuthProvider>(context, listen: false);
    final prefs = Provider.of<AppPreferencesProvider>(context, listen: false);

    // Double-safe session check: both local provider state and direct Firebase Auth instance cache
    if (auth.isAuthenticated || FirebaseAuth.instance.currentUser != null) {
      if (prefs.useBiometrics) {
        await _authenticateWithBiometric();
      } else {
        // Reset to Home tab before navigating
        if (mounted) context.read<NavigationProvider>().setIndex(0);
        _navigateTo(const MainNavScreen());
      }
    } else {
      _navigateTo(const SplashScreen());
    }
  }

  Future<void> _authenticateWithBiometric() async {
    final LocalAuthentication auth = LocalAuthentication();
    try {
      final bool isSupported = await auth.isDeviceSupported();
      final bool canCheck = await auth.canCheckBiometrics;
      if (!isSupported || !canCheck) {
        // Biometrics enabled but device does not support it
        if (mounted) context.read<NavigationProvider>().setIndex(0);
        _navigateTo(const MainNavScreen());
        return;
      }

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to unlock MY.LINE',
        biometricOnly: true,
      );

      if (didAuthenticate) {
        if (mounted) context.read<NavigationProvider>().setIndex(0);
        _navigateTo(const MainNavScreen());
      } else {
        setState(() {
          _showBiometricLock = true;
        });
      }
    } catch (e) {
      setState(() {
        _showBiometricLock = true;
      });
    }
  }

  void _navigateTo(Widget targetScreen) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => targetScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  Future<void> _handlePasswordFallbackOrSignOut() async {
    final auth = Provider.of<AppAuthProvider>(context, listen: false);
    await auth.signOut();
    _navigateTo(const SplashScreen());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background/Splash Content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(75),
                          child: Image.asset(
                            'assets/images/app_logo.jpg',
                            height: 125,
                            width: 125,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          "MY.LINE",
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 2,
                          width: 40,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "your style, your story".toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white54,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Premium Biometric Lock Overlay
          if (_showBiometricLock)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.85),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white10),
                          ),
                          child: const Icon(
                            Icons.lock_outline_rounded,
                            size: 64,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "MY.LINE is Locked",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Authentication is required to access your account",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _authenticateWithBiometric,
                            icon: const Icon(Icons.fingerprint_rounded, size: 24),
                            label: const Text(
                              "Unlock App",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: _handlePasswordFallbackOrSignOut,
                          child: const Text(
                            "Log Out / Use Password",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
