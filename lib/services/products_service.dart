import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:productes_app/models/models.dart';

import 'package:http/http.dart' as http;

class ProductsService extends ChangeNotifier {
  final String _baseURL = "adrianmatas-productesapp-default-rtdb.europe-west1.firebasedatabase.app";
  final List<Product> products = [];
  late Product selectedProduct;
  File? picture;

  bool isLoading = false;
  bool isSaving = false;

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
      await createProduct(product);
    } else {
      await updateProduct(product);
    }

    isSaving = false;
    notifyListeners();
  }

  Future<String> updateProduct(Product product) async {
    final Uri url = Uri.https(_baseURL, "products/${product.id}.json");
    await http.put(url, body: product.toJson());

    final int indexProducte = products.indexWhere(((element) => element.id == product.id));
    products[indexProducte] = product;

    return product.id!;
  }

  Future<String> createProduct(Product product) async {
    final Uri url = Uri.https(_baseURL, "products.json");
    final http.Response response = await http.post(url, body: product.toJson());
    final String id = json.decode(response.body)["name"];
    product.id = id;
    products.add(product);

    return product.id!;
  }

  void updateSelectedImage(String path) {
    picture = File.fromUri(Uri(path: path));
    selectedProduct.picture = path;

    notifyListeners();
  }

  Future<String?> uploadImage() async {
    if(picture == null) return null;

    isSaving = true;
    notifyListeners();

    final Uri url = Uri.parse("https://api.cloudinary.com/v1_1/vkqwnxst/image/upload?upload_preset=adrianmatas-shopapp");
    final http.MultipartRequest uploadRequest = http.MultipartRequest("POST", url);
    final http.MultipartFile file = await http.MultipartFile.fromPath("file", picture!.path);

    uploadRequest.files.add(file);

    final http.StreamedResponse streamResponse = await uploadRequest.send();
    final http.Response response = await http.Response.fromStream(streamResponse);
    if(response.statusCode != 200 && response.statusCode != 201) {
      print("Error");
      print(response.body);
      return null;
    }

    picture = null;
    final decodeData = json.decode(response.body);
    return decodeData["secure_url"];
  }
}