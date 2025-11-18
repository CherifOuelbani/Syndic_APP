class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.formattedPrice,
    this.comparePrice,
    this.formattedComparePrice,
    this.discountPercentage,
    this.isOnSale,
    this.stockStatus,
    this.mainImageUrl,
    this.imageUrls,
    this.category,
    this.userId,
    this.imageUrl,
    this.description,
  });

  final int id;
  final String name;
  final double price;
  final String? formattedPrice;
  final double? comparePrice;
  final String? formattedComparePrice;
  final int? discountPercentage;
  final bool? isOnSale;
  final String? stockStatus;
  final String? mainImageUrl;
  final List<String>? imageUrls;
  final String? category;
  final int? userId;
  final String? imageUrl;
  final String? description;

  // Helper getter for display price
  String get displayPrice => formattedPrice ?? '${price.toStringAsFixed(2)} TND';
  
  // Helper getter for display compare price
  String? get displayComparePrice => formattedComparePrice;
  
  // Helper getter for image URL (prioritizes main_image_url)
  String? get displayImageUrl {
    final url = mainImageUrl ?? imageUrl;
    if (url == null || url.isEmpty) return null;
    
    // If it's already a full URL, return as is
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    
    // If it's a relative path, make it absolute
    if (url.startsWith('/')) {
      return 'http://10.0.2.2:8000$url';
    }
    
    return url;
  }
  
  // Helper to check if product is on sale
  bool get hasDiscount => isOnSale == true && discountPercentage != null && discountPercentage! > 0;

  factory Product.fromMap(Map<String, dynamic> map) {
    double parsePrice(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0.0;
    }

    return Product(
      id: (map['id'] is int)
          ? map['id'] as int
          : int.tryParse(map['id'].toString()) ?? 0,
      name: map['name']?.toString() ?? 'Produit',
      price: parsePrice(map['price'] ?? map['formatted_price']),
      formattedPrice: map['formatted_price']?.toString(),
      comparePrice: map['compare_price'] != null
          ? parsePrice(map['compare_price'])
          : null,
      formattedComparePrice: map['formatted_compare_price']?.toString(),
      discountPercentage: map['discount_percentage'] is int
          ? map['discount_percentage'] as int
          : int.tryParse(map['discount_percentage']?.toString() ?? ''),
      isOnSale:
          map['is_on_sale'] == true || map['is_on_sale']?.toString() == 'true',
      stockStatus: map['stock_status']?.toString(),
      mainImageUrl: map['main_image_url']?.toString(),
      imageUrls: (map['image_urls'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      category: map['category']?.toString(),
      userId: map['user_id'] is int
          ? map['user_id'] as int
          : int.tryParse(map['user_id']?.toString() ?? ''),
      imageUrl: map['imageUrl']?.toString(),
      description: map['description']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'formatted_price': formattedPrice,
      'compare_price': comparePrice,
      'formatted_compare_price': formattedComparePrice,
      'discount_percentage': discountPercentage,
      'is_on_sale': isOnSale,
      'stock_status': stockStatus,
      'main_image_url': mainImageUrl,
      'image_urls': imageUrls,
      'category': category,
      'user_id': userId,
      'imageUrl': imageUrl,
      'description': description,
    }..removeWhere((key, value) => value == null);
  }

  @override
  String toString() => 'Product($id, $name, $price)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
