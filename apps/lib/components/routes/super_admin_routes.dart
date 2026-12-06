import 'package:flutter/material.dart';
import 'package:apps/screens/super_admin_screen/profile_screen/detail_profile_screen.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/detail_data_pegawai_upt.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/tambah_data_petugas.dart';
import 'package:apps/screens/super_admin_screen/dashboard_super_admin.dart';
import 'package:apps/screens/super_admin_screen/profile_screen/super_admin_profile_screen.dart';
import 'package:apps/screens/super_admin_screen/buat_akun_screen/buat_akun_screen.dart';
import 'package:apps/screens/super_admin_screen/daftar_akun_screen/daftar_akun_pegawai_screen.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/folder_upt_screen.dart';
import 'package:apps/screens/super_admin_screen/daftar_akun_screen/detail_akun_pegawai_screen.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/data_pegawai_upt.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/pilih_kepala_upt.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/setup_upt_screen.dart';

final Map<String, WidgetBuilder> superAdminRoutes = {
  DashboardSuperAdminScreen.routeName: (context) =>
      const DashboardSuperAdminScreen(),
  SuperAdminProfileScreen.routeName: (context) =>
      const SuperAdminProfileScreen(),
  DetailProfileSuperAdminScreen.routeName: (context) =>
      const DetailProfileSuperAdminScreen(),
  BuatAkunPegawaiScreen.routeName: (context) => const BuatAkunPegawaiScreen(),
  DaftarAkunPegawaiScreen.routeName: (context) =>
      const DaftarAkunPegawaiScreen(),
  DetailAkunPegawaiScreen.routeName: (context) =>
      const DetailAkunPegawaiScreen(),
  FolderDaftarUPTScreen.routeName: (context) => const FolderDaftarUPTScreen(),
  SetupUptScreen.routeName: (context) => const SetupUptScreen(),
  PilihKepalaUptScreen.routeName: (context) => const PilihKepalaUptScreen(),
  DataPegawaiUpt.routeName: (context) => const DataPegawaiUpt(),
  TambahDataPetugas.routeName: (context) => const TambahDataPetugas(),
  DetailDataPegawaiUPT.routeName: (context) => const DetailDataPegawaiUPT(),
};
