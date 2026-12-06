import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/components/body_detail_laporan.dart';

class KUPTDetailLaporanScreen extends StatelessWidget {
  const KUPTDetailLaporanScreen({super.key});
  static String routeName = '/kupt-detail-laporan';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailLaporanKUPT(),
    );
  }
}