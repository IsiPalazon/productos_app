import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:productos_app/models/product.dart';
import 'package:http/http.dart' as http;



class ProductService extends ChangeNotifier{

  final String _baseUrl = 'flutter-varios-3706e-default-rtdb.firebaseio.com';

  final List<Product> products = [];

  late Product? selectedProduct;

  File? newPictureFile;

  bool isLoading = true;
  bool isSaving = false;

  ProductService(){
    loadProducts();
  }

  Future loadProducts() async {

    isLoading = true;
    notifyListeners();

    final url = Uri.https(_baseUrl, 'products.json');
    final resp = await http.get(url);

    final Map<String, dynamic> productsMap = json.decode(resp.body);

    productsMap.forEach((key, value) {
      final tempProduct = Product.fromJson(value);
      tempProduct.id = key;
      products.add(tempProduct); 
    });

    isLoading = false;
    notifyListeners();

    return products;
  }

  Future saveOrCreateProduct(Product product) async {

    isSaving = true;
    notifyListeners();

    final pictureUrl = await uploadImage();
    if (pictureUrl != null) {
      product.picture = pictureUrl;
    }

    if(product.id == null){
      await createProduct(product);
    }else{
      await updateProduct(product);
    }

    newPictureFile = null;
    isSaving = false;
    notifyListeners();
  }

  Future<String> updateProduct(Product product) async {

    final url = Uri.https(_baseUrl, 'products/${product.id}.json');
    final resp = await http.put(
      url,
      body: json.encode(product.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
    
    final index = products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      products[index] = product;
    }

    print(resp.body);
    return product.id!;
  }

  Future<String> createProduct(Product product) async {

    final url = Uri.https(_baseUrl, 'products.json');
    final resp = await http.post(
      url,
      body: json.encode(product.toJson()), 
      headers: {'Content-Type': 'application/json'},
    );

    final decodedData = json.decode(resp.body);
    product.id = decodedData['name'];
    products.add(product); 
    return product.id!;
  }

  void updateSelectedProductImage(String path){

    selectedProduct?.picture = path;
    newPictureFile = File(path);

    Future.delayed(Duration.zero, () {
      notifyListeners();
    });
  }

  Future<String?> uploadImage() async {

    if(newPictureFile == null) return null;

    isSaving = true;
    notifyListeners();

    final url = Uri.parse('https://api.cloudinary.com/v1_1/dc08neodg/image/upload?upload_preset=products_app');

    final imageUploadRequest = http.MultipartRequest('POST', url);

    final file = await http.MultipartFile.fromPath('file', newPictureFile!.path);

    imageUploadRequest.files.add(file);

    final streamResponse = await imageUploadRequest.send();
    final resp = await http.Response.fromStream(streamResponse);

    if(resp.statusCode != 200 && resp.statusCode != 201){
      print('algo salió mal');
      print(resp.body);
      return null;
    }

    final decodedData = json.decode(resp.body);
    final imageUrl = decodedData['secure_url'];

    print(imageUrl);
    return imageUrl;
  }
}