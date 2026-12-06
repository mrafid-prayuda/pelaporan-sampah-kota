import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/screens/auth/login_screen.dart';

class ComponentMenuProfilePetugas extends StatefulWidget {
  final VoidCallback onRefresh;

  const ComponentMenuProfilePetugas({super.key, required this.onRefresh});

  @override
  State<ComponentMenuProfilePetugas> createState() =>
      _ComponentMenuProfilePetugasState();
}

class _ComponentMenuProfilePetugasState
    extends State<ComponentMenuProfilePetugas> {
  void _showDevDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: true,
      dismissOnBackKeyPress: true,
      title: 'Dalam Pengembangan',
      desc: 'Fitur Masih Dalam Pengembangan!',
      btnOkText: 'Oke',
      btnOkColor: const Color(0xFF00838F),
      btnOkOnPress: () {},
    ).show();
  }

  void _prosesLogout() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Keluar Akun',
      desc: 'Apakah Anda yakin ingin keluar dari akun ini?',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Keluar',
      btnOkColor: const Color(0xFFD32F2F),
      btnOkOnPress: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 5, bottom: 100),
      children: [
        _buildMenuCard(
          title: "Detail Profile",
          iconPath: "assets/images/icon/personal-information.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: () async {
            await Navigator.pushNamed(context, '/detail-profile-petugas');
            widget.onRefresh();
          },
        ),
        _buildMenuCard(
          title: "Pusat Bantuan",
          iconPath: "assets/images/icon/technical-support.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: _showDevDialog,
        ),
        _buildMenuCard(
          title: "Tentang Aplikasi",
          iconPath: "assets/images/icon/information.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: _showDevDialog,
        ),
        _buildMenuCard(
          title: "Keluar Akun",
          iconPath: "assets/images/icon/logout.png",
          themeColor: const Color(0xFFD32F2F),
          isLogout: true,
          onTap: _prosesLogout,
        ),
      ],
    );
  }

  Widget _buildMenuCard({
    required String title,
    required String iconPath,
    required Color themeColor,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10, left: 15, right: 15),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Row(
            children: [
              Image.asset(
                iconPath,
                height: 28,
                width: 28,
                errorBuilder: (context, error, stackTrace) => Icon(
                  isLogout
                      ? Icons.logout_rounded
                      : Icons.assignment_ind_rounded,
                  color: themeColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isLogout ? const Color(0xFFD32F2F) : darkColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_circle_right_outlined,
                color: themeColor,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
