import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/components/body_setup_upt.dart';

class SetupUptScreen extends StatelessWidget {
  const SetupUptScreen({super.key});
  static String routeName = '/setup-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(backgroundColor: primaryColor, body: const BodySetupUpt());
  }
}
