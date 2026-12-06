import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/upt_screen/components/body_daftar_upt_petugas.dart';

class DaftarUptPetugasScreen extends StatelessWidget {
  const DaftarUptPetugasScreen({super.key});
  static String routeName = '/daftar-upt-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDaftarUptPetugas(),
    );
  }
}
