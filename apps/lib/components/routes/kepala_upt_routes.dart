import 'package:flutter/material.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/kupt_detail_penugasan.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/daftar_tugas_kupt.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/kupt_atur_jadwal_petugas.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/kupt_daftar_laporan.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/kupt_detail_laporan.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/kupt_pilih_petugas.dart';
import 'package:apps/screens/kepala_upt_screen/profile_screen/detail_profile_kupt.dart';
import 'package:apps/screens/kepala_upt_screen/upt/detail_pegawai_upt_kupt.dart';
import 'package:apps/screens/kepala_upt_screen/upt/upt_kepala_upt_screen.dart';
import 'package:apps/screens/kepala_upt_screen/dashboard_kepala_upt.dart';
import 'package:apps/screens/kepala_upt_screen/profile_screen/kepala_upt_profile_screen.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/kupt_monitoring_tugas.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/kupt_tambah_petugas.dart';

final Map<String, WidgetBuilder> kepalaUPTRoutes = {
  DashboardKepalaUPTScreen.routeName: (context) =>
      const DashboardKepalaUPTScreen(),
  DetailProfileKUPTScreen.routeName: (context) =>
      const DetailProfileKUPTScreen(),
  KepalaUPTProfileScreen.routeName: (context) => const KepalaUPTProfileScreen(),
  UPTKepalaUPTScreen.routeName: (context) => const UPTKepalaUPTScreen(),
  DetailPegawaiUPTKUPT.routeName: (context) => const DetailPegawaiUPTKUPT(),
  KUPTDaftarLaporanScreen.routeName: (context) =>
      const KUPTDaftarLaporanScreen(),
  DetailPegawaiUPTKUPT.routeName: (context) => const DetailPegawaiUPTKUPT(),
  KUPTDetailLaporanScreen.routeName: (context) =>
      const KUPTDetailLaporanScreen(),
  KuptPilihPetugasScreen.routeName: (context) => const KuptPilihPetugasScreen(),
  KUPTAturJadwalPetugasScreen.routeName: (context) =>
      const KUPTAturJadwalPetugasScreen(),
  DaftarTugasKuptScreen.routeName: (context) => const DaftarTugasKuptScreen(),
  KUPTDetailPenugasanScreen.routeName: (context) =>
      const KUPTDetailPenugasanScreen(),
  KUPTTambahPetugasPenugasan.routeName: (context) =>
      const KUPTTambahPetugasPenugasan(),
  KUPTMonitoringProgressTugas.routeName: (context) =>
      const KUPTMonitoringProgressTugas(),
};
