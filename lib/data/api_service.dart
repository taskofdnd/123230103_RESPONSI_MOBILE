import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:responsi/models/product_model.dart';
import 'package:responsi/models/user_model.dart';

class ApiDataSource {
  // PERBAIKAN: Mengubah http menjadi https agar tidak diblokir oleh Android/iOS security
  static const String baseUrl = "https://fakestoreapi.com";

  static Future<List<ProductModel>> getAllProducts() async {
    final response = await http.get(Uri.parse("$baseUrl/products"));
    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      return data.map((json) => ProductModel.fromJson(json)).toList();
    } else {
      throw Exception("Gagal memuat daftar produk");
    }
  }

  static Future<ProductModel> getProductDetail(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/products/$id"));
    if (response.statusCode == 200) {
      return ProductModel.fromJson(json.decode(response.body));
    } else {
      throw Exception("Gagal memuat detail produk");
    }
  }

  static Future<String?> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "username": username,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['token'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<UserModel?> getUserProfile(String username) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/users"));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final userData = data.firstWhere(
          (u) => u['username'] == username,
          orElse: () => null,
        );
        if (userData != null) {
          return UserModel.fromJson(userData);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}