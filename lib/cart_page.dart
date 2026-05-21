import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/product_model.dart';
import 'detail_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Box _cartBox = Hive.box('cartBox');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Keranjang", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: _cartBox.listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text(
                "Keranjang Anda kosong",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final cartItems = box.values.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final Map<String, dynamic> rawData = Map<String, dynamic>.from(cartItems[index]);
              
              final ProductModel product = ProductModel.fromJson(rawData);

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DetailPage(productId: product.id)),
                  ),
                  leading: Image.network(
                    product.image, 
                    width: 50, 
                    height: 50, 
                    fit: BoxFit.contain
                  ),
                  title: Text(
                    product.title, 
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis, 
                    style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        "\$${product.price}", 
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            "${product.ratingRate}", 
                            style: const TextStyle(fontSize: 12, color: Colors.grey)
                          ),
                        ],
                      )
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () {
                      box.delete(product.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Produk dihapus dari keranjang")),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}