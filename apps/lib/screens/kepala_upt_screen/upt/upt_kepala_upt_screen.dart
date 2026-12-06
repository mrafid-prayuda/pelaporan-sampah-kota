import 'package:flutter/material.dart'; 
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/kepala_upt_screen/upt/components/body_screen.dart';

class UPTKepalaUPTScreen extends StatelessWidget {
  const UPTKepalaUPTScreen({super.key});
  static String routeName = '/upt-kepala-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      primary: true,
      backgroundColor: primaryColor,
      body: const BodyUPTkepalaUPT(),
    );
  }
}