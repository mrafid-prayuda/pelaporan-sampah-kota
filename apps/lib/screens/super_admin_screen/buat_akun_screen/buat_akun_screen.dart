import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/buat_akun_screen/components/body_screen.dart';

class BuatAkunPegawaiScreen extends StatelessWidget {
  const BuatAkunPegawaiScreen({super.key});
  static String routeName = '/buat-akun-pegawai';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(backgroundColor: primaryColor, body: BodyBuatAkunPegawai());
  }
//
}
