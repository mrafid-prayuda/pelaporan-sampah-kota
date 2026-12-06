import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/components/body_pegawai_upt.dart';

class DataPegawaiUpt extends StatelessWidget {
  const DataPegawaiUpt({super.key});
  static String routeName = '/data-pegawai-diupt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyPegawaiUpt(),
    );
  }
}
