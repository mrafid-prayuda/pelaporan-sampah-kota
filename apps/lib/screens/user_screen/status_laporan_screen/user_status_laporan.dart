import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/user_screen/status_laporan_screen/components/body_screen.dart';

class UserRiwayatLaporanScreen extends StatelessWidget {
  const UserRiwayatLaporanScreen({super.key});
  static String routeName = '/user-status-laporan';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: const BodyStatusLaporan(),
    );
  }
}
