import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/user_screen/profile_screen/components/body_detail_profile.dart';

class UserDetailProfileScreen extends StatefulWidget {
  const UserDetailProfileScreen({super.key});
  static String routeName = '/detail-profile-pengguna';

  @override
  State<UserDetailProfileScreen> createState() =>
      _UserDetailProfileScreenState();
}

class _UserDetailProfileScreenState extends State<UserDetailProfileScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: primaryColor,
      body: const BodyDetailProfileUser(),
    );
  }
}
