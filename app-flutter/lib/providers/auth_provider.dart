import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService authService;

  bool loading = false;
  bool isLoggedIn = false;
  String? role;
  Map<String, dynamic>? user;

  AuthProvider(this.authService) {
    _init();
  }

  // ---------------- Initialize session ----------------
  Future<void> _init() async {
    final session = await authService.loadSession();
    final token = session['token'];
    final savedRole = session['role'];

    if (token != null) {
      isLoggedIn = true;
      role = savedRole ?? "BUYER";
    }

    notifyListeners();
  }

  // ---------------- Normal login ----------------
  Future<void> login(String username, String password) async {
    loading = true;
    notifyListeners();

    try {
      final res = await authService.login(username, password);
      _handleAuthResponse(res);
    } catch (e) {
      throw Exception("Login failed: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ---------------- Google login ----------------
  Future<void> loginWithGoogle() async {
    loading = true;
    notifyListeners();

    try {
      final res = await authService.signInWithGoogle();

      if (res != null && res['error'] == null) {
        _handleAuthResponse(res);
      } else {
        throw Exception(res?['error'] ?? 'Google login failed');
      }
    } catch (e) {
      throw Exception("Google login failed: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ---------------- Signup ----------------
  Future<void> signup(
    String username,
    String email,
    String password,
    List<String> roles,
  ) async {
    loading = true;
    notifyListeners();

    try {
      await authService.signup(username, email, password, roles);
      // Auto-login after signup
      await login(username, password);
    } catch (e) {
      throw Exception("Signup failed: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ---------------- Logout ----------------
  Future<void> logout() async {
    await authService.logout();
    isLoggedIn = false;
    role = null;
    user = null;
    notifyListeners();
  }

  // ---------------- Internal ----------------
  void _handleAuthResponse(Map<String, dynamic> data) {
    user = data;
    isLoggedIn = true;

    // ✅ Get role directly if backend sends it
    if (data.containsKey('primaryRole')) {
      role = data['primaryRole']?.toString().toUpperCase();
    } else {
      // fallback if backend returns "roles": [...]
      final dynamicRoles = data['roles'] as List<dynamic>? ?? [];
      final roles = dynamicRoles.map((e) => e.toString()).toList();
      role = _parseRole(roles);
    }

    // ✅ No need to call saveSession — AuthService already handles it
    notifyListeners();
  }

  String _parseRole(List<String> roles) {
    if (roles.contains("ADMIN") || roles.contains("ROLE_ADMIN")) return "ADMIN";
    if (roles.contains("SELLER") || roles.contains("ROLE_SELLER")) {
      return "SELLER";
    }
    return "BUYER";
  }

  String getRole() => role ?? "BUYER";
}
