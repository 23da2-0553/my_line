import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'payment_method_screen.dart';
import '../utils/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../providers/cart_provider.dart';
import '../providers/app_preferences_provider.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../models/order_model.dart';
import 'main_nav_screen.dart';
import '../providers/navigation_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Map<String, String> _selectedPayment = {
    "type": "Credit Card",
    "title": "Visa Card",
    "subtitle": "**** **** **** 1234",
  };

  final TextEditingController _promoController = TextEditingController();
  String? _appliedPromo;
  double _discountPercent = 0;
  String? _promoError;

  // Supported promo codes
  static const Map<String, double> _promoCodes = {
    "MYLINE10": 0.10,
    "SAVE20": 0.20,
    "WELCOME15": 0.15,
  };

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    if (_promoCodes.containsKey(code)) {
      setState(() {
        _appliedPromo = code;
        _discountPercent = _promoCodes[code]!;
        _promoError = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("🎉 Promo code applied! ${(_discountPercent * 100).round()}% OFF"),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    } else {
      setState(() {
        _promoError = "Invalid promo code. Try: MYLINE10 or SAVE20";
        _appliedPromo = null;
        _discountPercent = 0;
      });
    }
  }

  void _removePromo() {
    setState(() {
      _appliedPromo = null;
      _discountPercent = 0;
      _promoError = null;
      _promoController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final double subtotal = cart.total;
        final double shipping = 300.00;
        final double discount = subtotal * _discountPercent;
        final double total = subtotal + shipping - discount;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text("Checkout", style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("ADDRESS"),
                const SizedBox(height: 12),
                _buildInfoCard(
                  context,
                  icon: Icons.location_on_rounded,
                  title: "Home",
                  subtitle: "315, Goldswells, Polgolla",
                  onAction: () {},
                ),

                const SizedBox(height: 24),
                _buildSectionHeader("PAYMENT"),
                const SizedBox(height: 12),
                _buildInfoCard(
                  context,
                  icon: _selectedPayment["type"] == "Paypal"
                      ? Icons.paypal_rounded
                      : _selectedPayment["type"] == "Apple Pay"
                          ? Icons.apple_rounded
                          : _selectedPayment["type"] == "Google Pay"
                              ? Icons.g_mobiledata_rounded
                              : Icons.credit_card_rounded,
                  title: _selectedPayment["title"]!,
                  subtitle: _selectedPayment["subtitle"]!,
                  onAction: () async {
                    final result = await Navigator.push<Map<String, String>>(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentMethodScreen()),
                    );
                    if (result != null) setState(() => _selectedPayment = result);
                  },
                ),

                // Promo code section
                const SizedBox(height: 24),
                _buildSectionHeader("PROMO CODE"),
                const SizedBox(height: 12),
                if (_appliedPromo != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_offer_rounded, color: AppColors.success, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_appliedPromo!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.success)),
                              Text("${(_discountPercent * 100).round()}% discount applied", style: const TextStyle(color: AppColors.success, fontSize: 12)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _removePromo,
                          child: const Icon(Icons.close_rounded, size: 18, color: AppColors.success),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: "Enter promo code",
                            prefixIcon: const Icon(Icons.local_offer_outlined, size: 18),
                            errorText: _promoError,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _applyPromo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text("Apply", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),

                const SizedBox(height: 32),
                Consumer<AppPreferencesProvider>(
                  builder: (context, prefs, _) =>
                      _buildOrderSummary(context, prefs, subtotal, shipping, discount, total),
                ),
                const SizedBox(height: 24),
                PremiumButton(
                  label: "Confirm Order",
                  onTap: () async {
                    final auth = context.read<AppAuthProvider>();
                    if (!auth.isAuthenticated) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text("Please sign in to place an order."),
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }
                    if (cart.items.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text("Your cart is empty!"),
                        backgroundColor: Colors.orange,
                      ));
                      return;
                    }
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => const Center(child: CircularProgressIndicator()),
                    );
                    try {
                      final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
                      final order = OrderModel(
                        id: orderId,
                        userId: auth.user!.uid,
                        items: cart.items,
                        totalAmount: total,
                        deliveryAddress: "315, Goldswells, Polgolla",
                        createdAt: DateTime.now(),
                      );
                      await FirestoreService().placeOrder(order);
                      if (context.mounted) {
                        Navigator.pop(context);
                        _showSuccessDialog(context, cart);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Failed to place order: $e"),
                          backgroundColor: Colors.red,
                        ));
                      }
                    }
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 24),
              const Text("Order Successful!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text("Your items are on the way and should arrive shortly.",
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, height: 1.5)),
              const SizedBox(height: 32),
              PremiumButton(
                label: "Back to Home",
                onTap: () {
                  cart.clearCart();
                  context.read<NavigationProvider>().setIndex(0);
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainNavScreen()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: AppColors.grey));
  }

  Widget _buildInfoCard(BuildContext context, {
    required IconData icon, required String title, required String subtitle, required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
          ),
          TextButton(
            onPressed: onAction,
            child: const Text("CHANGE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, AppPreferencesProvider prefs,
      double subtotal, double shipping, double discount, double total) {
    return Column(
      children: [
        _summaryRow(context, "Subtotal", prefs.formatPrice(subtotal)),
        const SizedBox(height: 8),
        _summaryRow(context, "Shipping", prefs.formatPrice(shipping)),
        if (discount > 0) ...[
          const SizedBox(height: 8),
          _summaryRow(context, "Discount ($_appliedPromo)", "-${prefs.formatPrice(discount)}", isDiscount: true),
        ],
        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
        _summaryRow(context, "Total", prefs.formatPrice(total), isTotal: true),
      ],
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value,
      {bool isTotal = false, bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(
          fontSize: isTotal ? 18 : 14,
          fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          color: isTotal ? Theme.of(context).textTheme.bodyLarge?.color : Colors.grey,
        )),
        Text(value, style: TextStyle(
          fontSize: isTotal ? 18 : 14,
          fontWeight: FontWeight.bold,
          color: isDiscount ? AppColors.success : null,
        )),
      ],
    );
  }
}
