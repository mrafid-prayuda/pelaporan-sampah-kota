import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/components/body_daftar_laporan.dart';

class KUPTDaftarLaporanScreen extends StatelessWidget {
  const KUPTDaftarLaporanScreen({super.key});
  static String routeName = '/kupt-daftar-laporan';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: const BodyDaftarLaporanKUPT(),
    );
  }
}