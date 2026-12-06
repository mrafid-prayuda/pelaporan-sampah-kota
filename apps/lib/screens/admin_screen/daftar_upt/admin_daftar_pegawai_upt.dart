import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/admin_screen/daftar_upt/components/body_daftar_pegawai_upt.dart';

class AdminDaftarPegawaiUptScreen extends StatelessWidget {
  const AdminDaftarPegawaiUptScreen({super.key});
  static String routeName = '/admin-daftar-pegawai-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const AdminBodyPegawaiUPT(),
    );
  }
}
