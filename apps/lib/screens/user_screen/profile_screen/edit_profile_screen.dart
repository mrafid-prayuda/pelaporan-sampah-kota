import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/user_screen/profile_screen/components/body_edit_profile.dart';

class UserEditProfileScreen extends StatelessWidget {
  const UserEditProfileScreen({super.key});
  static String routeName = '/edit-profile-pengguna';

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyEditProfileUser(),
    );
  }
}
