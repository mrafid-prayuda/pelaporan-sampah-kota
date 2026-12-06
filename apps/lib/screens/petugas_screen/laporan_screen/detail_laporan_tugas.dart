import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/components/body_detail_laporan_tugas.dart';

class DetailLaporanTugasPetugas extends StatelessWidget {
  const DetailLaporanTugasPetugas({super.key});
  static String routeName = '/detail-laporan-tugas-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailLaporanTugasPetugas(),
    );
  }
}
