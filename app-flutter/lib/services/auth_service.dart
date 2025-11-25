import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  late final Dio _dio;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthService() {
    const String ec2BaseUrl = "http://16.16.207.179:8080/api/auth";
    _dio = Dio(
      BaseOptions(
        baseUrl: ec2BaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {"Content-Type": "application/json"},
      ),
    );
  }

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    clientId:
        "483254164153-8mrueadra4evqlcqlpb99aumn5dpjg0i.apps.googleusercontent.com",
  );

  // ---------------- NORMAL LOGIN ----------------
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'username': username.trim(), 'password': password},
      );

      if (response.statusCode == 200 && response.data != null) {
        return await _saveSession(response.data);
      } else {
        throw Exception("Login failed: ${response.statusMessage}");
      }
    } on DioException catch (e) {
      throw Exception(
        "Login failed: ${e.response?.data ?? e.message ?? 'Unknown error'}",
      );
    }
  }

  // ---------------- SIGNUP ----------------
  Future<void> signup(
    String username,
    String email,
    String password,
    List<String> roles,
  ) async {
    try {
      final response = await _dio.post(
        "/signup",
        data: {
          "username": username.trim(),
          "email": email.trim(),
          "password": password,
          "roles": roles,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          "Signup failed: ${response.statusMessage ?? 'Unknown'}",
        );
      }
    } on DioException catch (e) {
      throw Exception(
        "Signup failed: ${e.response?.data ?? e.message ?? 'Unknown'}",
      );
    }
  }

  // ---------------- GOOGLE LOGIN ----------------
  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      GoogleSignInAccount? googleUser = kIsWeb
          ? await _googleSignIn.signInSilently()
          : null;
      googleUser ??= await _googleSignIn.signIn();

      if (googleUser == null) {
        return {'error': 'User cancelled Google login'};
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) return {'error': 'Failed to get Google ID token'};

      if (!kIsWeb) {
        final credential = GoogleAuthProvider.credential(
          idToken: idToken,
          accessToken: accessToken,
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
      }

      return await loginWithGoogle(idToken);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  // ---------------- BACKEND GOOGLE LOGIN ----------------
  Future<Map<String, dynamic>> loginWithGoogle(String idToken) async {
    try {
      final response = await _dio.post("/google", data: {"token": idToken});
      if (response.statusCode == 200 && response.data != null) {
        return await _saveSession(response.data);
      } else {
        throw Exception(
          "Google login failed: ${response.statusMessage ?? 'Unknown'}",
        );
      }
    } on DioException catch (e) {
      throw Exception(
        "Google login failed: ${e.response?.data ?? e.message ?? 'Unknown'}",
      );
    }
  }

  // ---------------- SESSION ----------------
  Future<Map<String, dynamic>> _saveSession(Map<String, dynamic> data) async {
    final token = data["accessToken"] ?? data["token"];
    final refreshToken = data["refreshToken"] ?? "";
    final roles = List<String>.from(data["roles"] ?? []);
    final role = _extractRole(roles);
    final username = data["username"] ?? "";

    final prefs = await SharedPreferences.getInstance();

    // ✅ Save tokens & user info
    await prefs.setString("token", token ?? "");
    await prefs.setString("refreshToken", refreshToken);
    await prefs.setString("role", role);
    await prefs.setString("username", username);

    // ✅ Also store in secure storage for Dio interceptor
    await _secureStorage.write(key: 'accessToken', value: token ?? '');
    await _secureStorage.write(key: 'refreshToken', value: refreshToken);
    await _secureStorage.write(key: 'roles', value: roles.join(','));

    // ✅ Force sync token into ApiService without restart
    try {
      final Dio dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';
    } catch (_) {}

    return {"token": token, "role": role, "roles": roles, "username": username};
  }

  Future<Map<String, String?>> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "token": prefs.getString("token"),
      "refreshToken": prefs.getString("refreshToken"),
      "role": prefs.getString("role"),
      "username": prefs.getString("username"),
    };
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _secureStorage.deleteAll();
  }

  Future<void> logout() async {
    try {
      await _googleSignIn.signOut();
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await clearSession();
  }

  String _extractRole(List<String> roles) {
    if (roles.isEmpty) return "BUYER";
    final normalized = roles.map((r) => r.toUpperCase()).toList();
    if (normalized.contains("ROLE_ADMIN") || normalized.contains("ADMIN")) {
      return "ADMIN";
    } else if (normalized.contains("ROLE_SELLER") ||
        normalized.contains("SELLER")) {
      return "SELLER";
    }
    return "BUYER";
  }

  // ---------------- AUTHORIZED REQUEST ----------------
  Future<Response> getProtectedData(String endpoint) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    return _dio.get(
      endpoint,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  // ... your existing methods (login, signup, saveSession, etc.)

  // ✅ This function safely retrieves the stored access token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
