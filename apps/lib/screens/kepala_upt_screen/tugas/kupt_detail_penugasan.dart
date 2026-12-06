import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/components/body_kupt_detail_penugasan.dart';

class KUPTDetailPenugasanScreen extends StatelessWidget {
  const KUPTDetailPenugasanScreen({super.key});
  static String routeName = '/kupt-detail-penugasan';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyKUPTDetailPenugasan(),
    );
  }
}
