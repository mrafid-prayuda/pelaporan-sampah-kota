import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/admin_screen/profile/components/body_detail_profile.dart';

class DetailProfileAdminScreen extends StatelessWidget {
  const DetailProfileAdminScreen({super.key});
  static String routeName = '/detail-profile-admin';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailProfileAdmin(),
    );
  }
}