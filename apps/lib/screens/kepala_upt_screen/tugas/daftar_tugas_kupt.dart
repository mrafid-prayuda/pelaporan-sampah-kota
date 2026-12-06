import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/components/body_daftar_tugas.dart';

class DaftarTugasKuptScreen extends StatelessWidget {
  const DaftarTugasKuptScreen({super.key});
  static String routeName = '/daftar-tugas-kupt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDaftarTugasKUPT(),
    );
  }
}
