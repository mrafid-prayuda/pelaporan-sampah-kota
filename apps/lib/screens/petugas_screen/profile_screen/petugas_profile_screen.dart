import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/petugas_screen/profile_screen/components/body_screen.dart';

class PetugasProfileScreen extends StatelessWidget {
  const PetugasProfileScreen({super.key});
  static String routeName = '/profile-petugas';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: BodyProfilePetugas(),
    );
  }
}
