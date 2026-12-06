import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/admin_screen/daftar_upt/components/body_screen.dart';

class AdminDaftarUptScreen extends StatelessWidget {
  const AdminDaftarUptScreen({super.key});
  static String routeName = '/admin-daftar-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: const DaftarUPTAdminBody(),
    );
  }
}
