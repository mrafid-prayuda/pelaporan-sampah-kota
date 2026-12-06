import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/profile_screen/components/body.dart';

class SuperAdminProfileScreen extends StatelessWidget {
  const SuperAdminProfileScreen({super.key});
  static String routeName = '/super-admin-profile';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: BodyProfileSuperAdmin(),
    );
  }
}
