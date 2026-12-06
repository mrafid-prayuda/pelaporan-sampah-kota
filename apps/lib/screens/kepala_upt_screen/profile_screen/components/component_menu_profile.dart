import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';

class ComponentMenuProfileKepalaUPT extends StatefulWidget {
  const ComponentMenuProfileKepalaUPT({super.key});

  @override
  State<ComponentMenuProfileKepalaUPT> createState() =>
      _ComponentMenuProfileKepalaUPTState();
}

class _ComponentMenuProfileKepalaUPTState
    extends State<ComponentMenuProfileKepalaUPT> {
  // ==========================================
  // FUNGSI LOG OUT SUPER AMAN
  // ==========================================
  void _prosesLogout() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Keluar Akun?',
      desc: 'Apakah Anda yakin ingin keluar dari aplikasi?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Keluar',
      btnCancelColor: Colors.grey,
      btnOkColor: redColor,
      btnCancelOnPress: () {},
      btnOkOnPress: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear(); // Hapus koper memori!

        if (!mounted) return;
        // Tendang balik ke Halaman Login (Pastikan route '/login' ada di main.dart lu ya)
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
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
          onTap: () {
            // Arahkan ke Detail Profile KUPT
            Navigator.pushNamed(context, '/kupt-detail-profile');
          },
        ),
        _buildMenuCard(
          title: "Pusat Bantuan",
          iconPath: "assets/images/icon/technical-support.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: () {},
        ),
        _buildMenuCard(
          title: "Tentang Aplikasi",
          iconPath: "assets/images/icon/information.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: () {},
        ),
        _buildMenuCard(
          title: "Keluar Akun",
          iconPath: "assets/images/icon/logout.png",
          themeColor: const Color(0xFFD32F2F),
          isLogout: true,
          onTap: _prosesLogout, // Panggil fungsi Logout!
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
      margin: const EdgeInsets.only(bottom: 12, left: 15, right: 15),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(15),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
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
                    fontSize: 16,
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
