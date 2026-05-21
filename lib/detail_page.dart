import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/api_service.dart';
import 'models/product_model.dart';
import 'cart_page.dart';

class DetailPage extends StatefulWidget {
  final int productId;
  const DetailPage({super.key, required this.productId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<ProductModel> _detailFuture;
  final Box _cartBox = Hive.box('cartBox');

  @override
  void initState() {
    super.initState();
    _detailFuture = ApiDataSource.getProductDetail(widget.productId);
  }

  bool _isInCart(int id) {
    return _cartBox.containsKey(id);
  }

  void _toggleCart(ProductModel product) {
    setState(() {
      if (_isInCart(product.id)) {
        _cartBox.delete(product.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produk dihapus dari keranjang")),
        );
      } else {
        // Simpan dalam format JSON dari model
        _cartBox.put(product.id, product.toJson());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produk ditambahkan ke keranjang")),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProductModel>(
      future: _detailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text("Detail")),
            body: const Center(child: CircularProgressIndicator(color: Colors.green)),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text("Detail")),
            body: Center(child: Text("Error: ${snapshot.error}")),
          );
        }

        final product = snapshot.data!;
        bool added = _isInCart(product.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text("Detail", style: TextStyle(color: Colors.black)),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage())),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.network(product.image, height: 250, fit: BoxFit.contain),
                ),
                const SizedBox(height: 20),
                Text(
                  product.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "\$${product.price}",
                  style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      "${product.ratingRate} (${product.ratingCount} ulasan)",
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text("Deskripsi Produk", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () => _toggleCart(product),
              style: ElevatedButton.styleFrom(
                backgroundColor: added ? Colors.grey[700] : Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(
                added ? "Sudah di Keranjang" : "Masukkan ke Keranjang",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        );
      },
    );
  }
}