import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:productes_app/models/models.dart';

import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier {
  final String _baseURL = "adrianmatas-productesapp-default-rtdb.europe-west1.firebasedatabase.app";
  final List<Product> products = [];

  bool isLoading = true;

  ProductsService(){
    loadProducts();
  }

  Future<void> loadProducts() async {
    final url = Uri.https(_baseURL, "products.json");
    final response = await http.get(url);

    final Map<String, dynamic> productsMap = json.decode(response.body);
  }
}