import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/admin_screen/daftar_laporan/components/body_kirim_laporan_upt.dart';

class AdminKirimLaporanUPT extends StatelessWidget {
  const AdminKirimLaporanUPT({super.key});
  static String routeName = '/admin-kirim-laporan-ke-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyAdminKirimLaporanUpt(),
    );
  }
}
