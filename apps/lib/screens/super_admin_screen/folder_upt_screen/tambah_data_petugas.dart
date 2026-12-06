import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/components/body_tambah_data_petugas.dart';

class TambahDataPetugas extends StatelessWidget {
  const TambahDataPetugas({super.key});
  static String routeName = '/tambah-data-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      body: const BodyTambahDataPetugas(),
      backgroundColor: primaryColor,
    );
  }
}
