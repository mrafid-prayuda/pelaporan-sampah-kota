import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/admin_screen/daftar_laporan/components/body_detail_laporan_admin.dart';

class DetailLaporanAdminScreen extends StatelessWidget {
  const DetailLaporanAdminScreen({super.key});
  static String routeName = '/detail-laporan-admin';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailLaporanAdmin(),
    );
  }
}
