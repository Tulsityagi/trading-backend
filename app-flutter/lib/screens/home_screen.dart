import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'buyer_home.dart';
import 'seller_home.dart';
import 'admin_home.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.getRole();

    if (role == "ADMIN") return const AdminHome();
    if (role == "SELLER") return const SellerHome();
    return const BuyerHome();
  }
}
