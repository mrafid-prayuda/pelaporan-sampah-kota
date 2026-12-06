import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/admin_screen/beranda/components/body_screen.dart';

class AdminBerandaScreen extends StatelessWidget {
  const AdminBerandaScreen({super.key});
  static String routeName = '/admin-beranda-screen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: const BodyAdminBerandaScreen(),
    );
  }
}