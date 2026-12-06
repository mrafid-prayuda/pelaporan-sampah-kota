import 'package:apps/screens/admin_screen/daftar_laporan/detail_laporan_admin.dart';
import 'package:apps/screens/admin_screen/daftar_laporan/kirim_laporan_upt.dart';
import 'package:apps/screens/admin_screen/daftar_upt/admin_daftar_pegawai_upt.dart';
import 'package:flutter/material.dart';
import 'package:apps/screens/admin_screen/profile/detail_profile_screen.dart';
import 'package:apps/screens/admin_screen/daftar_laporan/daftar_laporan_screen.dart';
import 'package:apps/screens/admin_screen/daftar_upt/admin_daftar_upt_screen.dart';
import 'package:apps/screens/admin_screen/beranda/admin_beranda_screen.dart';
import 'package:apps/screens/admin_screen/dashboard_admin.dart';
import 'package:apps/screens/admin_screen/profile/admin_profile_screen.dart';

final Map<String, WidgetBuilder> adminRoutes = {
  AdminDashboardScreen.routeName: (context) => const AdminDashboardScreen(),
  AdminProfileScreen.routeName: (context) => const AdminProfileScreen(),
  DetailProfileAdminScreen.routeName: (context) =>
      const DetailProfileAdminScreen(),
  AdminBerandaScreen.routeName: (context) => const AdminBerandaScreen(),
  AdminDaftarUptScreen.routeName: (context) => const AdminDaftarUptScreen(),
  AdminDaftarPegawaiUptScreen.routeName: (context) =>
      const AdminDaftarPegawaiUptScreen(),
  DaftarLaporanAdminScreen.routeName: (contkext) =>
      const DaftarLaporanAdminScreen(),
  DetailLaporanAdminScreen.routeName: (context) =>
      const DetailLaporanAdminScreen(),
  AdminKirimLaporanUPT.routeName: (context) => const AdminKirimLaporanUPT(),
};
