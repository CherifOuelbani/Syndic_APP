import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_application_1/components/api_service.dart';
import 'package:flutter_application_1/controllers/cart_controller.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/components/residant_nav_bar.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.productId, this.initial});

  final int productId;
  final Product? initial;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final ApiService _api = ApiService();
  final CartController _cart = CartController();
  Future<Product>? _future;
  int _quantity = 1;
  String? _activeImageUrl;

  @override
  void initState() {
    super.initState();
    _cart.refreshFromServer().catchError((_) {});
    _future = _load();
  }

  Future<Product> _load() async {
    try {
      final json = await _api.fetchProductByIdOrSlug(
        widget.productId.toString(),
      );
      
      if (json['success'] == true && json['data'] != null) {
        final map = json['data'] as Map<String, dynamic>;
        return Product.fromMap(map);
      }
    } catch (e) {
      print('Error loading product details: $e');
    }
    // Fallback to initial product if API fails
    if (widget.initial != null) return widget.initial!;
    // Minimal placeholder
    return Product(id: widget.productId, name: 'Produit', price: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Détails du produit',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Color(0xFF1E293B),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      bottomNavigationBar: const ResidentNavBar(currentIndex: 3),
      body: FutureBuilder<Product>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Erreur: ${snapshot.error}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _future = _load();
                          });
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Réessayer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF667EEA),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
              ),
            );
          }
          
          final product = snapshot.data!;
          _activeImageUrl ??= product.displayImageUrl;
          
          return SingleChildScrollView(
            child: Column(
              children: [
                _buildProductImages(product),
                _buildProductInfo(product),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductImages(Product product) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        child: _activeImageUrl != null && _activeImageUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: _activeImageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: const Color(0xFFF1F5F9),
                  child: const Center(
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: Color(0xFF94A3B8),
                      size: 64,
                    ),
                  ),
                ),
              )
            : Container(
                color: const Color(0xFFF1F5F9),
                child: const Center(
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xFF94A3B8),
                    size: 64,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildProductInfo(Product product) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product name
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          
          // Price and discount
          Row(
            children: [
              Text(
                product.displayPrice,
                style: const TextStyle(
                  color: Color(0xFF10B981),
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              const SizedBox(width: 12),
              if (product.hasDiscount && product.displayComparePrice != null)
                Text(
                  product.displayComparePrice!,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    decoration: TextDecoration.lineThrough,
                    fontSize: 16,
                  ),
                ),
              const Spacer(),
              if (product.hasDiscount)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '-${product.discountPercentage}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Category and stock status
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (product.category != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF667EEA).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.category_outlined,
                        size: 16,
                        color: Color(0xFF667EEA),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.category!,
                        style: const TextStyle(
                          color: Color(0xFF667EEA),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              if (product.stockStatus != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 16,
                        color: Color(0xFF10B981),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.stockStatus!,
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Description
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.description?.isNotEmpty == true 
                ? product.description! 
                : _generateProductDescription(product),
            style: const TextStyle(
              color: Color(0xFF475569),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          
          // Product Details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Détails du produit',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 12),
                _buildDetailRow('ID', product.id.toString()),
                _buildDetailRow('Catégorie', product.category ?? 'Non spécifiée'),
                _buildDetailRow('Statut', product.stockStatus ?? 'Non spécifié'),
                _buildDetailRow('Prix actuel', product.displayPrice),
                if (product.hasDiscount) ...[
                  _buildDetailRow('Prix original', product.displayComparePrice ?? 'N/A'),
                  _buildDetailRow('Remise', '${product.discountPercentage}%'),
                  _buildDetailRow('Économie', _calculateSavings(product)),
                ],
                if (product.userId != null)
                  _buildDetailRow('Vendeur ID', product.userId.toString()),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Quantity selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Quantité',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _quantity = _quantity > 1 ? _quantity - 1 : 1,
                      ),
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF667EEA).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$_quantity',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF667EEA),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _quantity += 1),
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: Color(0xFF667EEA),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Add to cart button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () async {
                try {
                  await _cart.add(product, quantity: _quantity);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} ajouté au panier (x$_quantity)'),
                      backgroundColor: const Color(0xFF10B981),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur: $e'),
                      backgroundColor: const Color(0xFFEF4444),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
              label: const Text(
                'Ajouter au panier',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _generateProductDescription(Product product) {
    final category = product.category ?? 'produit';
    final price = product.displayPrice;
    final discount = product.hasDiscount ? ' avec une remise de ${product.discountPercentage}%' : '';
    final stock = product.stockStatus?.toLowerCase() == 'in stock' ? 'disponible en stock' : 'stock limité';
    
    return 'Découvrez ce ${category.toLowerCase()} de qualité supérieure au prix de $price$discount. '
           'Ce produit est actuellement $stock et prêt à être expédié. '
           'Profitez de notre garantie qualité et de notre service client exceptionnel.';
  }

  String _calculateSavings(Product product) {
    if (!product.hasDiscount || product.comparePrice == null) return 'N/A';
    
    final originalPrice = product.comparePrice!;
    final currentPrice = product.price;
    final savings = originalPrice - currentPrice;
    
    return '${savings.toStringAsFixed(2)} TND';
  }
}
