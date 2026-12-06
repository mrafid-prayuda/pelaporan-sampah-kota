import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/user_screen/buat_laporan_screen/components/body_add_laporan.dart';

class UserAddLaporanScreen extends StatelessWidget {
  const UserAddLaporanScreen({super.key});
  static String routeName = '/user-buat-laporan';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: const BodyAddLaporan(),
    );
  }
}
