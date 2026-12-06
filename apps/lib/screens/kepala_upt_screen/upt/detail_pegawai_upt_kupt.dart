import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/upt/components/body_detail_pegawai_upt.dart';

class DetailPegawaiUPTKUPT extends StatelessWidget {
  const DetailPegawaiUPTKUPT({super.key});
  static String routeName = '/kupt-detail-pegawai-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const KUPTBodyDetailPegawaiUPT(),
    );
  }
}