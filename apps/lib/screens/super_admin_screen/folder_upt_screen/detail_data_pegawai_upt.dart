import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/components/body_detail_pegawai_upt.dart';

class DetailDataPegawaiUPT extends StatelessWidget {
  const DetailDataPegawaiUPT({super.key});
  static String routeName = '/detail-data-pegawai-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      body: const BodyDetailPegawaiUPT(),
      backgroundColor: primaryColor,
    );
  }
}
