import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:productes_app/models/models.dart';

import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier {
  final String _baseURL = "adrianmatas-productesapp-default-rtdb.europe-west1.firebasedatabase.app";
  final List<Product> products = [];
  late Product selectedProduct;

  bool isLoading = true;

  ProductsService(){
    loadProducts();
  }

  Future<void> loadProducts() async {
    isLoading = true;
    notifyListeners();

    final url = Uri.https(_baseURL, "products.json");
    final response = await http.get(url);

    final Map<String, dynamic> productsMap = json.decode(response.body);
    productsMap.forEach((key, value) {
      products.add(Product.fromMap(value, key));
    });

    isLoading = false;
    notifyListeners();
  }
}