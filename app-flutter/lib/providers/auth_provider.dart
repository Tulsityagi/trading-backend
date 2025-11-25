import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService authService;

  bool loading = false;
  bool isLoggedIn = false;
  String? role;
  Map<String, dynamic>? user;
  String? _token; // in-memory token for quick access

  AuthProvider(this.authService) {
    _init();
  }

  // ---------------- Initialize session ----------------
  Future<void> _init() async {
    final session = await authService.loadSession();
    final token = session['token'];
    final savedRole = session['role'];

    if (token != null && token.isNotEmpty) {
      _token = token;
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
      // authService.login returns the saved-session map (token, role, etc.)
      final res = await authService.login(username, password);
      _handleAuthResponse(res);
    } catch (e) {
      rethrow;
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
      rethrow;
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
      // after signup, perform login to obtain token & session
      await login(username, password);
    } catch (e) {
      rethrow;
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
    _token = null;
    notifyListeners();
  }

  // ---------------- Internal response handler ----------------
  void _handleAuthResponse(Map<String, dynamic> data) {
    // data is the map returned by AuthService.login() or loginWithGoogle()
    user = data;

    // token key might be "token" or "accessToken" depending on backend
    _token = data['token'] ?? data['accessToken'] ?? '';

    isLoggedIn = _token != null && _token!.isNotEmpty;

    if (data.containsKey('primaryRole')) {
      role = data['primaryRole']?.toString().toUpperCase();
    } else {
      final dynamicRoles = data['roles'] as List<dynamic>? ?? [];
      final roles = dynamicRoles.map((e) => e.toString()).toList();
      role = _parseRole(roles);
    }

    notifyListeners();
  }

  String _parseRole(List<String> roles) {
    final normalized = roles.map((r) => r.toUpperCase()).toList();
    if (normalized.contains("ADMIN") || normalized.contains("ROLE_ADMIN")) {
      return "ADMIN";
    }
    if (normalized.contains("SELLER") || normalized.contains("ROLE_SELLER")) {
      return "SELLER";
    }
    return "BUYER";
  }

  String getRole() => role ?? "BUYER";

  // public getter so other parts (or tests) can read token if needed
  String? get token => _token;
}
