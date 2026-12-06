import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/components/body_detail_berkas_laporan.dart';

class DetailBerkasLaporanPetugas extends StatelessWidget {
  const DetailBerkasLaporanPetugas({super.key});
  static String routeName = '/detail-berkas-laporan-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailBerkasLaporanPetugas(),
    );
  }
}
