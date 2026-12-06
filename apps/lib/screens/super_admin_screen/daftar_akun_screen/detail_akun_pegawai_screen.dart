import 'package:apps/components/colors.dart';
import 'package:flutter/material.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/daftar_akun_screen/components/body_detail_screen.dart';

class DetailAkunPegawaiScreen extends StatelessWidget {
  const DetailAkunPegawaiScreen({super.key});
  static String routeName = '/detail-akun-pegawai';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: BodyDetailAkunPegawai(),
    );
  }
}
