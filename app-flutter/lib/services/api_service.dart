import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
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

    dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.read(key: 'accessToken');
          if (token != null) {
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
              final token = await storage.read(key: 'accessToken');
              if (token != null) {
                err.requestOptions.headers['Authorization'] = 'Bearer $token';
              }
              try {
                final retryResponse = await dio!.fetch(err.requestOptions);
                return handler.resolve(retryResponse);
              } catch (_) {}
            }
          }
          return handler.next(err);
        },
      ),
    );
    _isDioInitialized = true;
  }

  // ---------------- BASE URL SETUP ----------------
  Future<String> _initBaseUrl() async {
    // ✅ Updated for AWS EC2 backend
    const String ec2BaseUrl = 'http://16.16.207.179:8080';

    if (kIsWeb) return ec2BaseUrl;

    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      final isEmulator = !androidInfo.isPhysicalDevice;

      // ✅ For both emulator and real Android device, use EC2
      return ec2BaseUrl;
    }

    if (Platform.isIOS) return ec2BaseUrl;
    return ec2BaseUrl;
  }

  // ---------------- AUTH METHODS ----------------

  Future<Response> login(String username, String password) async {
    await ensureInitialized();
    return dio!.post(
      '/api/auth/login',
      data: {'username': username.trim(), 'password': password},
    );
  }

  Future<Response> loginWithGoogle(String idToken) async {
    await ensureInitialized();
    return dio!.post('/api/auth/google', data: {'idToken': idToken});
  }

  Future<Response> signup(
    String username,
    String email,
    String password,
    List<String> roles,
  ) async {
    await ensureInitialized();
    return dio!.post(
      '/api/auth/signup',
      data: {
        "username": username.trim(),
        "email": email.trim(),
        "password": password,
        "roles": roles,
      },
    );
  }

  Future<void> saveSession(
    String accessToken,
    String refreshToken,
    List<String> roles,
  ) async {
    await storage.write(key: 'accessToken', value: accessToken);
    await storage.write(key: 'refreshToken', value: refreshToken);
    await storage.write(key: 'roles', value: roles.join(','));
  }

  Future<void> clearTokens() async => await storage.deleteAll();

  Future<bool> _refreshToken() async {
    final refresh = await storage.read(key: 'refreshToken');
    if (refresh == null) return false;
    try {
      final res = await dio!.post(
        '/api/auth/refresh-token',
        data: {'refreshToken': refresh},
      );
      final String newAccess =
          res.data['accessToken'] ?? res.data['token'] ?? '';
      final String newRefresh = res.data['refreshToken'] ?? refresh;
      final List<String> roles = List<String>.from(res.data['roles'] ?? []);
      if (newAccess.isNotEmpty) {
        await saveSession(newAccess, newRefresh, roles);
        return true;
      }
      return false;
    } catch (_) {
      await clearTokens();
      return false;
    }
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
      '/api/products',
      queryParameters: {
        'page': page,
        'size': size,
        'search': search,
        'sort': sort,
      },
    );
    return response.data;
  }

  Future<void> placeOrder(int sellerListingId, int quantity) async {
    await ensureInitialized();
    await dio!.post(
      '/api/orders',
      data: {'sellerListingId': sellerListingId, 'quantity': quantity},
    );
  }

  Future<List> getMyOrders() async {
    await ensureInitialized();
    final response = await dio!.get('/api/orders/my');
    return response.data;
  }

  // ---------------- SELLER METHODS ----------------

  Future<List> getMyListings() async {
    await ensureInitialized();
    final res = await dio!.get('/api/seller/listings');
    return res.data;
  }

  Future<void> createListing(int productId, double price) async {
    await ensureInitialized();
    await dio!.post(
      '/api/seller/listing/$productId',
      queryParameters: {'price': price},
    );
  }

  Future<void> deactivateListing(int listingId) async {
    await ensureInitialized();
    await dio!.put('/api/seller/listing/$listingId/deactivate');
  }

  Future<void> deleteListing(int listingId) async {
    await ensureInitialized();
    await dio!.delete('/api/seller/listing/$listingId');
  }

  Future<List> getSellerOrders() async {
    await ensureInitialized();
    final res = await dio!.get('/api/seller/orders');
    return res.data;
  }
}
