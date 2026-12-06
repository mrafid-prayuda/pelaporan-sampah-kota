import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/admin_screen/profile/components/body_screen.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});
  static String routeName = '/profile-admin';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: BodyProfileAdmin(),
    );
  }
}
