import 'package:flutter/material.dart';
import 'product.dart';
import 'product_detail_screen.dart';

class CategoryProductsScreen extends StatelessWidget {
  final String category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    // Todo 1 (done): build a filtered list containing only products
    // whose category matches this screen's category (e.g. only Electronics)
    final List<Product> filteredProducts = allProducts
        .where((p) => p.category == category)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: ListView.builder(
        itemCount: filteredProducts.length,
        itemBuilder: (context, index) {
          final product = filteredProducts[index];
          return ListTile(
            leading: Icon(product.icon),
            title: Text(product.name),
            trailing: Text('\$${product.price.toStringAsFixed(2)}'),
            onTap: () {
              // Todo 2 (done): call Navigator.push here, same pattern as Step 4
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(product: product),
                ),
              );
            },
          ); // ListTile
        },
      ), // ListView.builder
    ); // Scaffold
  }
}
