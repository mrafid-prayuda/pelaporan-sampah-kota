import 'package:flutter/material.dart';
import 'package:apps/screens/petugas_screen/dashboard_petugas.dart';
import 'package:apps/screens/petugas_screen/upt_screen/daftar_upt_petugas.dart';
import 'package:apps/screens/petugas_screen/tugas_screen/tugas_petugas_screen.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/detail_laporan_tugas.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/detail_berkas_laporan.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/laporan_petugas_screen.dart';
import 'package:apps/screens/petugas_screen/profile_screen/petugas_profile_screen.dart';
import 'package:apps/screens/petugas_screen/laporan_screen/petugas_konfirmasi_selesai.dart';
import 'package:apps/screens/petugas_screen/profile_screen/petugas_detail_profile_screen.dart';

final Map<String, WidgetBuilder> petugasRoutes = {
  DaftarLaporanPetugasScreen.routeName: (context) =>
      const DaftarLaporanPetugasScreen(),
  TugasPetugasLapanganScreen.routeName: (context) =>
      const TugasPetugasLapanganScreen(),
  DaftarUptPetugasScreen.routeName: (context) => const DaftarUptPetugasScreen(),
  PetugasDashboardScreen.routeName: (context) => const PetugasDashboardScreen(),
  PetugasProfileScreen.routeName: (context) => const PetugasProfileScreen(),
  PetugasDetailProfileScreen.routeName: (context) =>
      const PetugasDetailProfileScreen(),
  DetailLaporanTugasPetugas.routeName: (context) =>
      const DetailLaporanTugasPetugas(),
  DetailBerkasLaporanPetugas.routeName: (context) =>
      const DetailBerkasLaporanPetugas(),
  PetugasKonfirmasiTugasSelesai.routeName: (context) =>
      const PetugasKonfirmasiTugasSelesai(),
};
