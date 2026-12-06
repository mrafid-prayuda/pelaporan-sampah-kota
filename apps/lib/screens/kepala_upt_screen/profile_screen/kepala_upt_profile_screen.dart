import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/profile_screen/components/body_screen.dart';

class KepalaUPTProfileScreen extends StatelessWidget {
  const KepalaUPTProfileScreen({super.key});
  static String routeName = '/kepala-upt-profile';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: BodyProfileKepalaUPT(),
    );
  }
}
