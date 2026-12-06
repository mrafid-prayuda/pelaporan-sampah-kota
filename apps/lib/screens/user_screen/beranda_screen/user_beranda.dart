import 'package:flutter/material.dart';
import 'package:apps/screens/user_screen/beranda_screen/components/body_screen.dart';

class UserBerandaScreen extends StatelessWidget {
  const UserBerandaScreen({super.key});
  static String routeName = '/user-beranda';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      primary: true,
      body: BodyBerandaUser(),
    );
  }
}