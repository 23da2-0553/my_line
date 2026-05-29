import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../utils/app_theme.dart';
import '../providers/app_preferences_provider.dart';
import 'package:provider/provider.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  static const List<Map<String, dynamic>> _steps = [
    {"label": "Order Placed", "icon": Icons.receipt_long_rounded, "desc": "We received your order"},
    {"label": "Confirmed", "icon": Icons.check_circle_outline_rounded, "desc": "Order confirmed by store"},
    {"label": "Packed", "icon": Icons.inventory_2_outlined, "desc": "Items packed and ready"},
    {"label": "Shipped", "icon": Icons.local_shipping_outlined, "desc": "On the way to you"},
    {"label": "Delivered", "icon": Icons.home_outlined, "desc": "Delivered to your address"},
  ];

  int _statusIndex(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed': return 1;
      case 'packed': return 2;
      case 'shipped':
      case 'in transit': return 3;
      case 'delivered': return 4;
      default: return 0; // pending / processing
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered': return AppColors.success;
      case 'shipped':
      case 'in transit': return Colors.orange;
      case 'confirmed':
      case 'packed': return Colors.blue;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _statusIndex(order.status);
    final prefs = Provider.of<AppPreferencesProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Order #${order.id.replaceAll('ORD-', '')}",
            style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: _statusColor(order.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: _statusColor(order.status).withValues(alpha: 0.3)),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: TextStyle(color: _statusColor(order.status), fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Tracking Timeline
            Text("Order Tracking", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ...List.generate(_steps.length, (i) {
              final isDone = i <= currentStep;
              final isActive = i == currentStep;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDone ? Theme.of(context).primaryColor : Theme.of(context).dividerColor,
                        ),
                        child: Icon(_steps[i]["icon"] as IconData, size: 18,
                            color: isDone ? Colors.white : Colors.grey),
                      ),
                      if (i < _steps.length - 1)
                        Container(
                          width: 2, height: 44,
                          color: i < currentStep ? Theme.of(context).primaryColor : Theme.of(context).dividerColor,
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_steps[i]["label"] as String,
                              style: TextStyle(
                                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                                fontSize: 14,
                                color: isDone ? Theme.of(context).textTheme.bodyLarge?.color : Colors.grey,
                              )),
                          const SizedBox(height: 2),
                          Text(_steps[i]["desc"] as String,
                              style: TextStyle(fontSize: 12, color: isDone ? Colors.grey : Colors.grey.shade400)),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),

            const Divider(height: 32),

            // Order Summary
            Text("Order Summary", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...order.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: item.product.imageUrl.startsWith('http')
                        ? Image.network(item.product.imageUrl, width: 60, height: 60, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(width: 60, height: 60, color: Colors.grey.shade200))
                        : Image.asset(item.product.imageUrl, width: 60, height: 60, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(width: 60, height: 60, color: Colors.grey.shade200)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text("Size: ${item.size}  ×${item.quantity}",
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(prefs.formatPrice(item.product.price * item.quantity),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            )),

            const Divider(height: 24),

            // Price breakdown
            _priceRow("Subtotal", prefs.formatPrice(order.totalAmount - 300)),
            const SizedBox(height: 8),
            _priceRow("Shipping", prefs.formatPrice(300)),
            const SizedBox(height: 8),
            _priceRow("Total", prefs.formatPrice(order.totalAmount), isTotal: true),

            const Divider(height: 32),

            // Delivery address
            Text("Delivery Address", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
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
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.location_on_rounded, size: 20, color: Theme.of(context).primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(order.deliveryAddress,
                        style: const TextStyle(fontSize: 14, height: 1.4)),
                  ),
                ],
              ),
            ),

            // Order date
            const SizedBox(height: 16),
            Center(
              child: Text(
                "Ordered on ${_formatDate(order.createdAt)}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: isTotal ? null : Colors.grey)),
        Text(value, style: TextStyle(fontSize: isTotal ? 16 : 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }
}
