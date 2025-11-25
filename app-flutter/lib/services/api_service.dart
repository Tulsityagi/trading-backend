import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ApiService {
  Dio? dio;
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? baseUrl;
  bool _isDioInitialized = false;

  ApiService();

  // ---------------- INIT DIO ----------------
  Future<void> ensureInitialized() async {
    if (_isDioInitialized) return;
    baseUrl = await _initBaseUrl();

    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl!,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    final token = await _getToken();
    if (token != null && token.isNotEmpty) {
      dio!.options.headers['Authorization'] = 'Bearer $token';
    }

    dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (err, handler) async {
          final res = err.response;
          if (res != null &&
              res.statusCode == 401 &&
              err.requestOptions.extra['retried'] != true) {
            err.requestOptions.extra['retried'] = true;

            final refreshed = await _refreshToken();
            if (refreshed) {
              final newToken = await _getToken();
              if (newToken != null && newToken.isNotEmpty) {
                err.requestOptions.headers['Authorization'] =
                    'Bearer $newToken';
              }

              try {
                final retryResponse = await dio!.fetch(err.requestOptions);
                return handler.resolve(retryResponse);
              } catch (e) {
                debugPrint("🔁 Retry failed after token refresh: $e");
              }
            }
          }
          return handler.next(err);
        },
      ),
    );

    _isDioInitialized = true;
  }

  // ---------------- BASE URL ----------------
  Future<String> _initBaseUrl() async {
    const String ec2BaseUrl = 'http://16.16.207.179:8080/api';
    if (kIsWeb) return ec2BaseUrl;
    if (Platform.isAndroid || Platform.isIOS) return ec2BaseUrl;
    return ec2BaseUrl;
  }

  // ---------------- TOKEN HANDLING ----------------
  Future<String?> _getToken() async {
    String? token = await storage.read(key: 'accessToken');

    if (token == null || token.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('token');
        if (token != null && token.isNotEmpty) {
          await storage.write(key: 'accessToken', value: token);
        }
      } catch (e) {
        debugPrint("⚠️ Failed to load token from prefs: $e");
      }
    }

    debugPrint("🔑 Current Access Token: $token");
    return token;
  }

  Future<void> saveSession(
    String accessToken,
    String refreshToken,
    List<String> roles,
  ) async {
    await storage.write(key: 'accessToken', value: accessToken);
    await storage.write(key: 'refreshToken', value: refreshToken);
    await storage.write(key: 'roles', value: roles.join(','));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', accessToken);
  }

  Future<void> clearTokens() async {
    await storage.deleteAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<bool> _refreshToken() async {
    final refresh = await storage.read(key: 'refreshToken');
    if (refresh == null) return false;

    try {
      final res = await dio!.post(
        '/auth/refresh-token',
        data: {'refreshToken': refresh},
      );

      final String newAccess =
          res.data['accessToken'] ?? res.data['token'] ?? '';
      final String newRefresh = res.data['refreshToken'] ?? refresh;
      final List<String> roles = List<String>.from(res.data['roles'] ?? []);

      if (newAccess.isNotEmpty) {
        await saveSession(newAccess, newRefresh, roles);
        dio!.options.headers['Authorization'] = 'Bearer $newAccess';
        debugPrint("✅ Token refreshed successfully");
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("❌ Token refresh failed: $e");
      await clearTokens();
      return false;
    }
  }

  // ---------------- AUTH METHODS ----------------
  Future<Response> login(String username, String password) async {
    await ensureInitialized();
    return dio!.post(
      '/auth/login',
      data: {'username': username.trim(), 'password': password},
    );
  }

  Future<Response> loginWithGoogle(String idToken) async {
    await ensureInitialized();
    return dio!.post('/auth/google', data: {'token': idToken});
  }

  Future<Response> signup(
    String username,
    String email,
    String password,
    List<String> roles,
  ) async {
    await ensureInitialized();
    return dio!.post(
      '/auth/signup',
      data: {
        "username": username.trim(),
        "email": email.trim(),
        "password": password,
        "roles": roles,
      },
    );
  }

  // ---------------- BUYER METHODS ----------------
  Future<Map<String, dynamic>> getProducts({
    int page = 0,
    int size = 10,
    String search = '',
    String sort = 'name',
  }) async {
    await ensureInitialized();
    final response = await dio!.get(
      '/products',
      queryParameters: {
        'page': page,
        'size': size,
        'search': search,
        'sort': sort,
      },
    );
    return response.data;
  }

  // ✅ NEW: Fetch only APPROVED products for buyer
  Future<List<dynamic>> getApprovedProducts() async {
    await ensureInitialized();
    final response = await dio!.get('/buyer/products');
    return response.data;
  }

  Future<void> placeOrder(int sellerListingId, int quantity) async {
    await ensureInitialized();
    await dio!.post(
      '/orders',
      data: {'sellerListingId': sellerListingId, 'quantity': quantity},
    );
  }

  Future<List> getMyOrders() async {
    await ensureInitialized();
    final response = await dio!.get('/orders/my');
    return response.data;
  }

  // ---------------- SELLER METHODS ----------------
  // ---------------- SELLER METHODS ----------------
  Future<List> getMyListings() async {
    await ensureInitialized();
    final res = await dio!.get('/seller/listings');
    return res.data;
  }

  // Seller adds a new product (optional, only if seller can propose products)
  Future<void> createSellerProduct({
    required String name,
    required String description,
    required double price,
    String? imageUrl,
  }) async {
    await ensureInitialized();
    await dio!.post(
      '/seller/products',
      data: {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
      },
    );
  }

  // Seller creates listing for existing approved product
  Future<void> createListingForProduct(int productId, double price) async {
    await ensureInitialized();
    await dio!.post(
      '/seller/listings/$productId',
      queryParameters: {'price': price},
    );
  }

  // Seller deactivates listing
  Future<void> deactivateListing(int listingId) async {
    await ensureInitialized();
    await dio!.put('/seller/listings/$listingId/deactivate');
  }

  // Seller deletes listing
  Future<void> deleteListing(int listingId) async {
    await ensureInitialized();
    await dio!.delete('/seller/listings/$listingId');
  }

  // Seller views orders
  Future<List> getSellerOrders() async {
    await ensureInitialized();
    final res = await dio!.get('/seller/orders');
    return res.data;
  }

  // ---------------- ADMIN METHODS ----------------
  Future<List> getAllOrders() async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty)
      throw Exception("No access token found");

    try {
      final res = await dio!.get(
        '/admin/orders',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return res.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        debugPrint("⚠️ Unauthorized - refreshing token...");
        final refreshed = await _refreshToken();
        if (refreshed) return getAllOrders();
      }
      rethrow;
    }
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty)
      throw Exception("No access token found");

    await dio!.put(
      '/orders/$orderId/status',
      queryParameters: {'status': status},
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<void> addProductWithImage({
    required String name,
    required String description,
    required double price,
    required File imageFile,
  }) async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty)
      throw Exception("No access token found");

    final formData = FormData.fromMap({
      "name": name,
      "description": description,
      "price": price,
      "file": await MultipartFile.fromFile(imageFile.path),
    });

    await dio!.post(
      '/admin/product',
      data: formData,
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'multipart/form-data',
        },
      ),
    );
  }

  // ✅ Admin: Get pending & approved products
  Future<List<dynamic>> getPendingProducts() async {
    await ensureInitialized();
    final res = await dio!.get('/admin/products/pending');
    return res.data;
  }

  Future<List<dynamic>> getApprovedProductsAdmin() async {
    await ensureInitialized();
    final res = await dio!.get('/admin/products');
    return res.data;
  }

  // ✅ Admin: Approve or Reject Product
  Future<void> approveProduct(int productId, bool approve) async {
    await ensureInitialized();
    await dio!.put(
      '/admin/product/$productId/status',
      queryParameters: {'approve': approve},
    );
  }

  // ✅ JSON-based product addition (no file upload)
  Future<void> addProduct({
    required String name,
    required String description,
    required double price,
    required String imageUrl,
  }) async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty)
      throw Exception("No access token found");

    final data = {
      "name": name,
      "description": description,
      "price": price,
      "imageUrl": imageUrl,
    };

    await dio!.post(
      '/admin/product',
      data: data,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<List> getAllUsers() async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty)
      throw Exception("No access token found");

    try {
      final res = await dio!.get(
        '/admin/users',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return res.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        debugPrint("⚠️ Unauthorized - refreshing token...");
        final refreshed = await _refreshToken();
        if (refreshed) return getAllUsers();
      }
      rethrow;
    }
  }

  Future<void> deleteUser(int userId) async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty)
      throw Exception("No access token found");

    await dio!.delete(
      '/admin/users/$userId',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }

  Future<Map<String, dynamic>> getAdminReports() async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No access token found. Please login again.');
    }

    try {
      final res = await dio!.get(
        '/admin/reports',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return res.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        debugPrint('⚠️ Unauthorized - refreshing token...');
        final refreshed = await _refreshToken();
        if (refreshed) return getAdminReports();
      }
      rethrow;
    }
  }

  // ✅ Token getter (unchanged)
  Future<String?> getToken() async {
    try {
      const storage = FlutterSecureStorage();
      String? token = await storage.read(key: 'accessToken');
      if (token == null || token.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('token');
      }
      return token;
    } catch (e) {
      print("⚠️ Error getting token: $e");
      return null;
    }
  }

  Future<List<dynamic>> filterUsers({
    String? role,
    DateTime? date, // The specific day to filter by
  }) async {
    await ensureInitialized();
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception("No access token found");
    }

    final params = <String, dynamic>{};
    if (role != null && role.isNotEmpty) {
      params['role'] = role;
    }
    if (date != null) {
      // Send as "YYYY-MM-DD"
      params['date'] = date.toIso8601String().split('T').first;
    }

    final res = await dio!.get(
      '/users',
      queryParameters: params,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
    return res.data;
  }
}
