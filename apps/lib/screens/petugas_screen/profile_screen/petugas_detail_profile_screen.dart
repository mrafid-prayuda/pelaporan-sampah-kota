import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/profile_screen/components/body_detail_profile_petugas.dart';

class PetugasDetailProfileScreen extends StatelessWidget {
  const PetugasDetailProfileScreen({super.key});
  static String routeName = '/detail-profile-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailProfilePetugas(),
    );
  }
}
