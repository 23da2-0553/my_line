import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _orderUpdates = true;
  bool _promotions = true;
  bool _newArrivals = false;
  bool _wishlistAlerts = true;
  bool _appUpdates = false;

  final List<Map<String, dynamic>> _notifications = [
    {
      "icon": Icons.local_shipping_rounded,
      "iconColor": const Color(0xFF4CAF50),
      "title": "Order Delivered!",
      "body": "Your order #ORD-10234 has been delivered successfully.",
      "time": "2 hours ago",
      "read": false,
    },
    {
      "icon": Icons.local_offer_rounded,
      "iconColor": const Color(0xFFFF9800),
      "title": "Flash Sale – 30% Off!",
      "body": "Hurry! Our weekend flash sale ends in 24 hours. Shop now.",
      "time": "Yesterday",
      "read": false,
    },
    {
      "icon": Icons.favorite_rounded,
      "iconColor": const Color(0xFFE53935),
      "title": "Wishlist Price Drop",
      "body": "The 'Red Flowing Maxi Dress' in your wishlist is now 15% off.",
      "time": "2 days ago",
      "read": true,
    },
    {
      "icon": Icons.new_releases_rounded,
      "iconColor": const Color(0xFF2196F3),
      "title": "New Collection Arrived",
      "body": "Check out our latest Women's Spring collection!",
      "time": "3 days ago",
      "read": true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Notifications", style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => setState(() {
              for (var n in _notifications) {
                n["read"] = true;
              }
            }),
            child: const Text("Mark all read", style: TextStyle(color: Colors.grey, fontSize: 13)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Notification Preferences
          const Text("Preferences", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildToggle("Order Updates", "Shipping and delivery status", Icons.shopping_bag_outlined, _orderUpdates, (v) => setState(() => _orderUpdates = v)),
          _buildToggle("Promotions & Offers", "Sales and discount alerts", Icons.local_offer_outlined, _promotions, (v) => setState(() => _promotions = v)),
          _buildToggle("New Arrivals", "Latest products and collections", Icons.new_releases_outlined, _newArrivals, (v) => setState(() => _newArrivals = v)),
          _buildToggle("Wishlist Alerts", "Price drops on saved items", Icons.favorite_outline, _wishlistAlerts, (v) => setState(() => _wishlistAlerts = v)),
          _buildToggle("App Updates", "News and feature announcements", Icons.system_update_outlined, _appUpdates, (v) => setState(() => _appUpdates = v)),
          const SizedBox(height: 28),
          const Text("Recent", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._notifications.map((n) => _buildNotificationTile(n)),
        ],
      ),
    );
  }

  Widget _buildToggle(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).iconTheme.color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile(Map<String, dynamic> n) {
    return GestureDetector(
      onTap: () => setState(() => n["read"] = true),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: n["read"] ? Theme.of(context).cardColor : Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: n["read"] ? Theme.of(context).dividerColor : Theme.of(context).primaryColor.withValues(alpha: 0.15)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (n["iconColor"] as Color).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(n["icon"] as IconData, color: n["iconColor"] as Color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(n["title"] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      if (!(n["read"] as bool))
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(n["body"] as String, style: TextStyle(color: Colors.grey.shade600, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text(n["time"] as String, style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
