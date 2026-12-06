import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/super_admin_screen/profile_screen/components/body_detail_profile.dart';

class DetailProfileSuperAdminScreen extends StatelessWidget {
  const DetailProfileSuperAdminScreen({super.key});
  static String routeName = '/detail-profile-super-admin';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailProfileSuperAdmin(),
    );
  }
}
