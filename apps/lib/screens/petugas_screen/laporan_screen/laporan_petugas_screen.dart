import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/components/body_laporan_petugas.dart';

class DaftarLaporanPetugasScreen extends StatelessWidget {
  const DaftarLaporanPetugasScreen({super.key});
  static String routeName = '/daftar-laporan-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDaftarLaporanPetugas(),
    );
  }
}
