// lib/models/product.dart

class Product {
  final int id;
  final String name;
  final double price;
  final double? originalPrice; // if set, item is on sale
  final bool isNew;
  final int stockQuantity;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviews;
  final List<String> sizes;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    this.isNew = false,
    this.stockQuantity = 50,
    required this.category,
    required this.imageUrl,
    required this.rating,
    required this.reviews,
    required this.sizes,
    required this.description,
  });

  bool get isOnSale => originalPrice != null && originalPrice! > price;

  int get discountPercent {
    if (!isOnSale) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  factory Product.fromMap(Map<String, dynamic> map, int id) {
    return Product(
      id: id,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: map['originalPrice'] != null
          ? (map['originalPrice'] as num).toDouble()
          : null,
      isNew: map['isNew'] ?? false,
      stockQuantity: map['stockQuantity'] ?? 50,
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      reviews: map['reviews'] ?? 0,
      sizes: List<String>.from(map['sizes'] ?? []),
      description: map['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      if (originalPrice != null) 'originalPrice': originalPrice,
      'isNew': isNew,
      'stockQuantity': stockQuantity,
      'category': category,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviews': reviews,
      'sizes': sizes,
      'description': description,
    };
  }
}

// Sample data — prices in LKR
final List<Product> sampleProducts = [
  Product(
    id: 1,
    name: "Red Flowing Maxi Dress",
    price: 4500.00,
    originalPrice: 5990.00,
    isNew: false,
    stockQuantity: 8,
    category: "Women",
    imageUrl:
        "https://images.unsplash.com/photo-1595777457583-95e059d581b8?q=80&w=1964&auto=format&fit=crop",
    rating: 4.8,
    reviews: 142,
    sizes: ["XS", "S", "M", "L", "XL"],
    description:
        "Stunning red maxi dress with a flowing A-line silhouette. Perfect for garden parties and formal events. Features a flattering fit through the bodice with a full, dramatic skirt.",
  ),
  Product(
    id: 2,
    name: "White Off-Shoulder Mini Dress",
    price: 3800.00,
    isNew: true,
    stockQuantity: 15,
    category: "Women",
    imageUrl:
        "https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?q=80&w=1976&auto=format&fit=crop",
    rating: 4.7,
    reviews: 98,
    sizes: ["XS", "S", "M", "L"],
    description:
        "Elegant white off-shoulder mini dress with a relaxed, airy fit. Features soft ruffled neckline detailing — effortlessly chic for summer days and evening outings.",
  ),
  Product(
    id: 3,
    name: "Red Floral Wrap Dress",
    price: 5200.00,
    originalPrice: 6500.00,
    isNew: false,
    stockQuantity: 3,
    category: "Women",
    imageUrl:
        "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?q=80&w=1946&auto=format&fit=crop",
    rating: 4.9,
    reviews: 215,
    sizes: ["XS", "S", "M", "L"],
    description:
        "Bold red floral wrap dress with a flattering V-neckline and cinched waist. The vibrant print and midi length make it a standout piece for any occasion.",
  ),
  Product(
    id: 4,
    name: "Purple Off-Shoulder Evening Dress",
    price: 4800.00,
    isNew: true,
    stockQuantity: 20,
    category: "Women",
    imageUrl:
        "https://images.unsplash.com/photo-1566174053879-31528523f8ae?q=80&w=2008&auto=format&fit=crop",
    rating: 4.6,
    reviews: 175,
    sizes: ["S", "M", "L", "XL"],
    description:
        "Sophisticated rich purple off-shoulder evening dress with a sleek, form-fitting silhouette. Perfect for special occasions, cocktail parties, and date nights.",
  ),
  Product(
    id: 11,
    name: "Men's Casual Denim Shirt",
    price: 1900.00,
    originalPrice: 2500.00,
    isNew: false,
    stockQuantity: 30,
    category: "Men",
    imageUrl:
        "https://images.unsplash.com/photo-1521572267360-ee0c2909d518?q=80&w=1964&auto=format&fit=crop",
    rating: 4.8,
    reviews: 245,
    sizes: ["S", "M", "L", "XL", "XXL"],
    description:
        "Relaxed-fit men's chambray denim shirt with classic button-up styling. Versatile and comfortable — wear it open over a tee or buttoned up for a smart-casual look.",
  ),
  Product(
    id: 12,
    name: "Chambray Polka-Dot Shirt",
    price: 2800.00,
    isNew: true,
    stockQuantity: 12,
    category: "Men",
    imageUrl:
        "https://images.unsplash.com/photo-1596755094514-f87e34085b2c?q=80&w=1976&auto=format&fit=crop",
    rating: 4.7,
    reviews: 180,
    sizes: ["S", "M", "L", "XL"],
    description:
        "Stylish blue chambray shirt with subtle polka-dot print. Lightweight and breathable fabric with a standard collar — a fresh take on the classic button-up.",
  ),
  Product(
    id: 13,
    name: "Slim Fit Dark Wash Jeans",
    price: 3500.00,
    originalPrice: 4200.00,
    isNew: false,
    stockQuantity: 25,
    category: "Men",
    imageUrl:
        "https://images.unsplash.com/photo-1542272604-787c3835535d?q=80&w=1926&auto=format&fit=crop",
    rating: 4.6,
    reviews: 320,
    sizes: ["30", "32", "34", "36"],
    description:
        "Premium dark wash denim jeans with a slim tapered fit. Crafted from stretch denim for all-day comfort. Features classic 5-pocket styling with branded rivets and stitching.",
  ),
  Product(
    id: 15,
    name: "Caramel Bomber Jacket",
    price: 5800.00,
    isNew: true,
    stockQuantity: 7,
    category: "Men",
    imageUrl:
        "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?q=80&w=1936&auto=format&fit=crop",
    rating: 4.9,
    reviews: 95,
    sizes: ["M", "L", "XL"],
    description:
        "Warm caramel-brown bomber jacket with a smooth satin-like finish, ribbed cuffs, and hem. A statement outerwear piece that pairs perfectly with jeans or chinos.",
  ),
  Product(
    id: 17,
    name: "Minimalist Leather Watch",
    price: 8500.00,
    originalPrice: 11000.00,
    isNew: false,
    stockQuantity: 5,
    category: "Men",
    imageUrl:
        "https://images.unsplash.com/photo-1524592094714-0f0654e20314?q=80&w=1999&auto=format&fit=crop",
    rating: 4.7,
    reviews: 65,
    sizes: ["One Size"],
    description:
        "Elegant minimalist timepiece with a clean white dial and genuine brown leather strap. Slim profile design with a scratch-resistant face — refined style for everyday wear.",
  ),
  Product(
    id: 18,
    name: "Classic White Baseball Cap",
    price: 1500.00,
    isNew: false,
    stockQuantity: 40,
    category: "Men",
    imageUrl:
        "https://images.unsplash.com/photo-1588850561407-ed78c282e89b?q=80&w=1936&auto=format&fit=crop",
    rating: 4.5,
    reviews: 130,
    sizes: ["Adjustable"],
    description:
        "Clean and versatile white baseball cap made from premium cotton twill. Features a structured front panel, curved brim, and adjustable back strap for a perfect fit.",
  ),
  Product(
    id: 21,
    name: "Denim Jacket with Sheepskin Collar",
    price: 3200.00,
    originalPrice: 3900.00,
    isNew: false,
    stockQuantity: 10,
    category: "Children",
    imageUrl: "assets/images/child_product_2.png",
    rating: 4.8,
    reviews: 56,
    sizes: ["2T", "3T", "4T", "5T", "6"],
    description:
        "• Denim jacket with sheepskin collar\n• Textured knit polo shirt\n• Chino pants\n• Camel twill boots",
  ),
  Product(
    id: 22,
    name: "Organic Cotton-Velvet Dress",
    price: 2500.00,
    isNew: true,
    stockQuantity: 18,
    category: "Children",
    imageUrl: "assets/images/velvet_dress.png",
    rating: 4.9,
    reviews: 42,
    sizes: ["3T", "4T", "5T", "6", "7"],
    description:
        "• Organic cotton-velvet dress\n• Cable-knit beanie\n• Cotton tights\n• Buckle boots",
  ),

  Product(
    id: 24,
    name: "Toddler Girls Princess Sequin Dress",
    price: 3500.00,
    originalPrice: 4200.00,
    isNew: true,
    stockQuantity: 15,
    category: "Children",
    imageUrl: "https://i5.walmartimages.com/seo/Zpanxa-Toddler-Girls-Princess-Dress-Little-Party-Wedding-Formal-Dresses-Evening-Puff-Sleeve-Sequin-Kids-Pageant-Flower-Girl-Birthday-Gifts-Multicolor_bf7d745e-4066-448b-87fe-cdbba6efc941.559d9ac140b4745e7171a091de6bbc49.jpeg",
    rating: 4.8,
    reviews: 56,
    sizes: ["2T", "3T", "4T", "5T", "6"],
    description:
        "Multicolor toddler girls princess dress featuring puff sleeves and sequin details. Perfect for parties, weddings, and formal events.",
  ),
  Product(
    id: 25,
    name: "Classic Leather Chelsea Boots",
    price: 6500.00,
    isNew: false,
    stockQuantity: 9,
    category: "Shoes",
    imageUrl: "assets/images/chelsea_boots.png",
    rating: 4.8,
    reviews: 112,
    sizes: ["US 6", "US 7", "US 8", "US 9", "US 10"],
    description:
        "Classic black leather Chelsea boots featuring a stacked heel and secure side zipper closure. The perfect elevated everyday boot.",
  ),
  Product(
    id: 26,
    name: "Cotton-Velvet Mary Janes",
    price: 3200.00,
    originalPrice: 3800.00,
    isNew: true,
    stockQuantity: 14,
    category: "Shoes",
    imageUrl: "assets/images/mary_janes.png",
    rating: 4.9,
    reviews: 65,
    sizes: ["US 5", "US 6", "US 7", "US 8", "US 9"],
    description:
        "• Cotton-velvet Mary Janes\n• Easy velcro strap\n• Soft, flexible sole\n• Comfort footbed",
  ),
  Product(
    id: 27,
    name: "Nubuck Heavy-Duty Boots",
    price: 7500.00,
    isNew: true,
    stockQuantity: 4,
    category: "Shoes",
    imageUrl: "assets/images/nubuck_boots.png",
    rating: 4.8,
    reviews: 95,
    sizes: ["US 7", "US 8", "US 9", "US 10", "US 11"],
    description:
        "• Nubuck leather construction\n• Padded ankle support\n• Commando lugged sole\n• Padded heavy-duty design",
  ),
  Product(
    id: 28,
    name: "Bamboo Fleece Lounge Set",
    price: 2500.00,
    isNew: true,
    stockQuantity: 20,
    category: "Children",
    imageUrl: "assets/images/lounge_set.png",
    rating: 4.8,
    reviews: 12,
    sizes: ["2T", "3T", "4T", "5T", "6"],
    description:
        "• Bamboo fleece lounge set\n• Relaxed fit\n• Small comfort item included",
  ),
  Product(
    id: 29,
    name: "Toddler Cotton Tee & Beanie Set",
    price: 2500.00,
    isNew: true,
    stockQuantity: 15,
    category: "Children",
    imageUrl: "https://images.unsplash.com/photo-1622290291468-a28f7a7dc6a8?q=80&w=1972&auto=format&fit=crop",
    rating: 4.7,
    reviews: 18,
    sizes: ["2T", "3T", "4T", "5T", "6"],
    description:
        "• Organic cotton t-shirt\n• Cable-knit beanie\n• Patterned socks\n• Teddy bear and toy camera included",
  ),
  Product(
    id: 30,
    name: "Smocked Organic Linen Dress",
    price: 2200.00,
    isNew: true,
    stockQuantity: 25,
    category: "Children",
    imageUrl: "assets/images/linen_dress.png",
    rating: 4.9,
    reviews: 24,
    sizes: ["2T", "3T", "4T", "5T", "6"],
    description:
        "• Organic linen dress\n• Peter Pan collar\n• Smocking detail\n• Coordinated tights included",
  ),
  Product(
    id: 31,
    name: "Suede Slingback Kitten Heels",
    price: 4500.00,
    isNew: true,
    stockQuantity: 15,
    category: "Shoes",
    imageUrl: "assets/images/shoe_product_1.png",
    rating: 4.8,
    reviews: 12,
    sizes: ["US 7", "US 8", "US 9", "US 10"],
    description:
        "• Suede slingback kitten heels\n• 1.5-inch fluted heel\n• Pointed metal-tip toe\n• Gold chain detail\n• Versatile fit",
  ),
];
