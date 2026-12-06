import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/components/body_screen.dart';

class FolderDaftarUPTScreen extends StatelessWidget {
  const FolderDaftarUPTScreen({super.key});
  static String routeName = '/folder-daftar-upt';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: BodyFolderDaftarUPT(),
    );
  }
}