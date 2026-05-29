import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../utils/app_theme.dart';
import '../widgets/custom_widgets.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../providers/recently_viewed_provider.dart';
import '../providers/app_preferences_provider.dart';
import 'cart_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late String _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.contains("M") ? "M" : widget.product.sizes.first;
    // Track recently viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecentlyViewedProvider>().addProduct(widget.product);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildImageSection(),
              _buildDetailsSection(),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          _buildTopButtons(),
          _buildBottomAction(),
        ],
      ),
    );
  }

  Widget _buildTopButtons() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _circleButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
            Consumer<WishlistProvider>(
              builder: (context, wishlist, child) {
                final isFav = wishlist.isFavorite(widget.product.id);
                return _circleButton(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  () {
                    wishlist.toggleWishlist(widget.product);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(isFav ? "${widget.product.name} removed from wishlist" : "${widget.product.name} added to wishlist!"),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ));
                  },
                  iconColor: isFav ? AppColors.error : (Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.black),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap, {Color? iconColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Icon(icon, color: iconColor ?? Theme.of(context).iconTheme.color, size: 20),
      ),
    );
  }

  Widget _buildImageSection() {
    return SliverToBoxAdapter(
      child: Stack(
        children: [
          Hero(
            tag: widget.product.id,
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.50,
              width: double.infinity,
              child: widget.product.imageUrl.startsWith('http')
                  ? Image.network(widget.product.imageUrl, fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(color: Colors.grey.shade200,
                          child: const Center(child: CircularProgressIndicator()));
                      },
                      errorBuilder: (_, _, _) => Container(color: AppColors.lightGrey,
                        child: const Column(mainAxisAlignment: MainAxisAlignment.center,
                          children: [Icon(Icons.broken_image_rounded, size: 50, color: AppColors.grey), SizedBox(height: 12),
                            Text("Could not load image", style: TextStyle(color: AppColors.grey))])))
                  : Image.asset(widget.product.imageUrl, fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: AppColors.lightGrey,
                        child: const Column(mainAxisAlignment: MainAxisAlignment.center,
                          children: [Icon(Icons.broken_image_rounded, size: 50, color: AppColors.grey)]))),
            ),
          ),
          // Sale or New badge on image
          if (widget.product.isOnSale)
            Positioned(
              bottom: 20, left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                child: Text("-${widget.product.discountPercent}% OFF",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          if (widget.product.isNew && !widget.product.isOnSale)
            Positioned(
              bottom: 20, left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(20)),
                child: const Text("NEW ARRIVAL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailsSection() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name + Price row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(widget.product.name, style: AppTextStyles.headline)),
                const SizedBox(width: 16),
                Consumer<AppPreferencesProvider>(
                  builder: (context, prefs, _) {
                    if (widget.product.isOnSale) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(prefs.formatPrice(widget.product.price),
                              style: AppTextStyles.headline.copyWith(color: Colors.red)),
                          Text(prefs.formatPrice(widget.product.originalPrice!),
                              style: const TextStyle(color: Colors.grey, fontSize: 14,
                                  decoration: TextDecoration.lineThrough)),
                        ],
                      );
                    }
                    return Text(prefs.formatPrice(widget.product.price), style: AppTextStyles.headline);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Rating row
            Row(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.accent, size: 20),
                const SizedBox(width: 4),
                Text("${widget.product.rating}", style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text("(${widget.product.reviews} Reviews)", style: const TextStyle(color: AppColors.grey)),
                const Spacer(),
                // Stock indicator
                _buildStockBadge(),
              ],
            ),
            const SizedBox(height: 24),

            // Size section header with Size Guide button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SectionHeader(title: "Select Size"),
                GestureDetector(
                  onTap: _showSizeGuide,
                  child: Text("Size Guide",
                      style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600, fontSize: 13,
                          decoration: TextDecoration.underline, decorationColor: Theme.of(context).primaryColor)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizeSelector(
              sizes: widget.product.sizes,
              selectedSize: _selectedSize,
              onSizeSelected: (size) => setState(() => _selectedSize = size),
            ),
            const SizedBox(height: 32),
            const SectionHeader(title: "Description"),
            const SizedBox(height: 12),
            Text(widget.product.description, style: AppTextStyles.body),
          ],
        ),
      ),
    );
  }

  Widget _buildStockBadge() {
    final stock = widget.product.stockQuantity;
    if (stock <= 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
        child: const Text("Out of Stock", style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
      );
    } else if (stock <= 5) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
        child: Text("Only $stock left!", style: const TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.bold)),
      );
    } else if (stock <= 10) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
        child: Text("$stock in stock", style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: const Text("In Stock", style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  void _showSizeGuide() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text("Size Guide", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Table(
              border: TableBorder.all(color: Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(8)),
              columnWidths: const {0: FlexColumnWidth(1.5), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1)},
              children: [
                _tableRow(["Size", "Chest (cm)", "Waist (cm)", "Hip (cm)"], isHeader: true),
                _tableRow(["XS", "82–85", "62–65", "88–91"]),
                _tableRow(["S", "86–90", "66–70", "92–96"]),
                _tableRow(["M", "91–95", "71–75", "97–101"]),
                _tableRow(["L", "96–101", "76–81", "102–107"]),
                _tableRow(["XL", "102–108", "82–88", "108–114"]),
                _tableRow(["XXL", "109–116", "89–96", "115–122"]),
              ],
            ),
            const SizedBox(height: 16),
            Text("Measurements in centimetres. For best fit, measure yourself and compare.", textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  TableRow _tableRow(List<String> cells, {bool isHeader = false}) {
    return TableRow(
      decoration: BoxDecoration(color: isHeader ? Theme.of(context).primaryColor.withValues(alpha: 0.1) : null),
      children: cells.map((cell) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Text(cell, textAlign: TextAlign.center,
            style: TextStyle(fontWeight: isHeader ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
      )).toList(),
    );
  }

  Widget _buildBottomAction() {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [BoxShadow(color: AppColors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: PremiumButton(
          label: widget.product.stockQuantity <= 0 ? "Out of Stock" : "Add to Cart",
          icon: Icons.shopping_bag_outlined,
          onTap: widget.product.stockQuantity <= 0 ? () {} : () {
            context.read<CartProvider>().addItem(widget.product, _selectedSize);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text("${widget.product.name} added to cart!"),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              action: SnackBarAction(
                label: "VIEW CART",
                textColor: AppColors.accent,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              ),
            ));
          },
        ),
      ),
    );
  }
}
