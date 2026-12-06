import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/size_config.dart';
import 'package:apps/screens/auth/login_screen.dart';
import 'package:apps/screens/user_screen/user_dashboard.dart';
import 'package:apps/screens/super_admin_screen/dashboard_super_admin.dart';
import 'package:apps/screens/admin_screen/dashboard_admin.dart';
import 'package:apps/screens/petugas_screen/dashboard_petugas.dart';
import 'package:apps/screens/kepala_upt_screen/dashboard_kepala_upt.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static String routeName = "/splash-screen";

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final role = prefs.getString('role');

    Timer(const Duration(seconds: 2), () {
      if (token != null && role != null) {
        Widget targetScreen = const UserDashboardScreen();

        if (role == 'super_admin') {
          targetScreen = const DashboardSuperAdminScreen();
        } else if (role == 'admin') {
          targetScreen = const AdminDashboardScreen();
        } else if (role == 'kepala_upt') {
          targetScreen = const DashboardKepalaUPTScreen();
        } else if (role == 'petugas') {
          targetScreen = const PetugasDashboardScreen();
        }

        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                targetScreen,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const LoginScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              SizedBox(height: getProportionateScreenHeight(40)),
              FadeTransition(
                opacity: _fadeAnimation,
                child: Image.asset(
                  'assets/images/Slash.png',
                  width: getProportionateScreenWidth(320),
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),
              ScaleTransition(
                scale: _scaleAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Image.asset(
                    'assets/images/Logo/White Logo Mini.png',
                    width: getProportionateScreenWidth(300),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Text(
                      "Copyright© LaporBersih",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: getProportionateScreenWidth(12),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: getProportionateScreenHeight(6)),
                    Text(
                      "Dinas Lingkungan Hidup Kota Bandar Lampung",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: getProportionateScreenWidth(12),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: getProportionateScreenHeight(40)),
            ],
          ),
        ),
      ),
    );
  }
}
