import 'dart:convert';
import 'package:flutter/services.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    this.material = '',
    this.credit = '',
  });

  final int id;
  final String name;
  final String description;
  final int price;
  final String category;
  final String image;
  final String material, credit;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int,
    name: json['name'] as String,
    description: json['description'] as String,
    price: json['price'] as int,
    category: json['category'] as String,
    image: json['image'] as String,
    material: json['material'] as String? ?? '',
    credit: json['credit'] as String? ?? '',
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'category': category,
    'image': image,
    'material': material,
    'credit': credit,
  };

  static Future<List<Product>> load() async {
    final raw = await rootBundle.loadString('assets/products.json');
    return (jsonDecode(raw) as List)
        .cast<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList(growable: false);
  }
}

String priceLabel(int price) => '$price USD';
