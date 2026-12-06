import 'package:flutter/material.dart';
import 'package:apps/screens/splash_screen.dart';
import 'package:apps/screens/auth/login_screen.dart';
import 'package:apps/screens/auth/register_screen.dart';

final Map<String, WidgetBuilder> authRoutes = {
  SplashScreen.routeName: (context) => const SplashScreen(),
  LoginScreen.routeName: (context) => const LoginScreen(),
  RegisterScreen.routeName: (context) => const RegisterScreen(),
};