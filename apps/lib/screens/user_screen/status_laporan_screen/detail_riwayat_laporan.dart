import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/user_screen/status_laporan_screen/components/body_detail_laporan.dart';

class DetailRiwayatLaporanUser extends StatelessWidget {
  final Map<String, dynamic> laporanData;

  const DetailRiwayatLaporanUser({super.key, required this.laporanData});
  static String routeName = '/detail-riwayat-laporan-user';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: BodyDetailLaporanUser(laporanData: laporanData),
    );
  }
}
