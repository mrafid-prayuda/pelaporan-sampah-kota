import 'package:flutter/material.dart';
import 'package:apps/screens/user_screen/user_dashboard.dart';
import 'package:apps/screens/user_screen/beranda_screen/user_beranda.dart';
import 'package:apps/screens/user_screen/buat_laporan_screen/user_add_laporan.dart';
import 'package:apps/screens/user_screen/status_laporan_screen/user_status_laporan.dart';
import 'package:apps/screens/user_screen/profile_screen/user_profile_screen.dart';
import 'package:apps/screens/user_screen/profile_screen/detail_profile_screen.dart';
import 'package:apps/screens/user_screen/profile_screen/edit_profile_screen.dart';

final Map<String, WidgetBuilder> userRoutes = {
  UserDashboardScreen.routeName: (context) => const UserDashboardScreen(),
  UserBerandaScreen.routeName: (context) => const UserBerandaScreen(),
  UserAddLaporanScreen.routeName: (context) => const UserAddLaporanScreen(),
  UserRiwayatLaporanScreen.routeName: (context) => const UserRiwayatLaporanScreen(),
  UserProfileScreen.routeName: (context) => const UserProfileScreen(),
  UserDetailProfileScreen.routeName: (context) => const UserDetailProfileScreen(),
  UserEditProfileScreen.routeName: (context) => const UserEditProfileScreen(),
};