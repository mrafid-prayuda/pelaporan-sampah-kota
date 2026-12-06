import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/components/body_petugas_konfirmasi_selesai.dart';

class PetugasKonfirmasiTugasSelesai extends StatelessWidget {
  const PetugasKonfirmasiTugasSelesai({super.key});
  static String routeName = '/petugas-konfirmasi-tugas-selesai';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyPetugasKonfirmasiTugasSelesai(),
    );
  }
}
