import 'package:flutter/material.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/components/body_pilih_petugas.dart';

class KuptPilihPetugasScreen extends StatelessWidget {
  const KuptPilihPetugasScreen({super.key});
  static String routeName = '/kupt-pilih-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyKUPTPilihPetugas(),
    );
  }
}
