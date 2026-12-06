import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/tugas_screen/components/body_tugas_petugas.dart';

class TugasPetugasLapanganScreen extends StatelessWidget {
  const TugasPetugasLapanganScreen({super.key});
  static String routeName = 'tugas-petugas-lapangan';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyTugasPetugasLapangan(),
    );
  }
}
