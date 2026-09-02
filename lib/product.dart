import 'package:flutter/material.dart';

class Product {
  final IconData icon;
  final String name;
  final String category;
  final double price;

  const Product({
    required this.icon,
    required this.name,
    required this.category,
    required this.price,
  });
}

const List<Product> allProducts = [
  Product(
    icon: Icons.headphones,
    name: 'Wireless Headphones',
    category: 'Electronics',
    price: 59.99,
  ),
  Product(
    icon: Icons.watch,
    name: 'Smart Watch',
    category: 'Electronics',
    price: 129.99,
  ),
  Product(
    icon: Icons.checkroom,
    name: 'Denim Jacket',
    category: 'Clothing',
    price: 45.00,
  ),
  Product(
    icon: Icons.local_cafe,
    name: 'Ceramic Mug',
    category: 'Home',
    price: 12.50,
  ),
  Product(
    icon: Icons.backpack,
    name: 'Travel Backpack',
    category: 'Accessories',
    price: 74.99,
  ),
];
