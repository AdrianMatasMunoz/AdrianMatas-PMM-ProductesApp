import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:productes_app/models/models.dart';

import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier {
  final String _baseURL = "adrianmatas-productesapp-default-rtdb.europe-west1.firebasedatabase.app";
  final List<Product> products = [];
  late Product selectedProduct;

  bool isLoading = true;
  bool isSaving = true;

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

  Future<void> saveOrCreateProduct(Product product) async {
    isSaving = true;
    notifyListeners();

    if(product.id == null) {

    } else {
      await updateProduct(product);
    }

    isSaving = false;
    notifyListeners();
  }

  Future<String> updateProduct(Product product) async {
    final Uri url = Uri.https(_baseURL, "products/${product.id}.json");
    final http.Response response = await http.put(url, body: product.toJson());
    final String decodeData = response.body;

    final int indexProducte = products.indexWhere(((element) => element.id == product.id));
    products[indexProducte] = product;

    return product.id!;
  }
}