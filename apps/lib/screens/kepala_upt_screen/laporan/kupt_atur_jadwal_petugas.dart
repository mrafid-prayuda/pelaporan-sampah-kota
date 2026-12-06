import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/components/body_atur_jadwal.dart';

class KUPTAturJadwalPetugasScreen extends StatelessWidget {
  const KUPTAturJadwalPetugasScreen({super.key});
  static String routeName = '/kupt-atur-jadwal-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyKUPTAturJadwalPetugas(),
    );
  }
}
