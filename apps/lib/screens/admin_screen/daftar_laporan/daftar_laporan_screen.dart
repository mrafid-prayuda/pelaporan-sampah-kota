import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/admin_screen/daftar_laporan/components/body_screen.dart';

class DaftarLaporanAdminScreen extends StatefulWidget {
  const DaftarLaporanAdminScreen({super.key});
  static String routeName = '/daftar-laporan-admin';

  @override
  State<DaftarLaporanAdminScreen> createState() =>
      _DaftarLaporanAdminScreenState();
}

class _DaftarLaporanAdminScreenState extends State<DaftarLaporanAdminScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDaftarLaporanAdmin(),
    );
  }
}
