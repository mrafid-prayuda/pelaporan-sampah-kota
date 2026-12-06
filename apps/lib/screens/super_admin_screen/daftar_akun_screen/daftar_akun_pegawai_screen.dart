import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/daftar_akun_screen/components/body_screen.dart';

class DaftarAkunPegawaiScreen extends StatelessWidget {
  const DaftarAkunPegawaiScreen({super.key});
  static String routeName = '/daftar-akun-pegawai';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: BodyDaftarAkunPegawai(),
    );
  }
}
