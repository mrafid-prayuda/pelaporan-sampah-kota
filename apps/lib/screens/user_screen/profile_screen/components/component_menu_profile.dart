import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/screens/auth/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ComponentMenuProfile extends StatefulWidget {
  // ==========================================
  // FIX BUG: Kabel komunikasi buat Auto-Refresh
  // ==========================================
  final VoidCallback onRefresh;

  const ComponentMenuProfile({
    super.key,
    required this.onRefresh,
  }); // Wajib diisi dari BodyUserProfile

  @override
  State<ComponentMenuProfile> createState() => _ComponentMenuProfileState();
}

class _ComponentMenuProfileState extends State<ComponentMenuProfile> {
  void _prosesKeluarAkun() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Konfirmasi Keluar',
      desc: 'Apakah Anda yakin ingin keluar dari akun ini?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Keluar',
      btnCancelColor: Colors.grey,
      btnOkColor: const Color(0xFFD32F2F),
      btnCancelOnPress: () {},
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
            // Tunggu Halaman Detail selesai dikunjungi
            await Navigator.pushNamed(context, '/detail-profile-pengguna');
            // FIX BUG: Teriak ke BodyUserProfile buat Refresh Data!
            widget.onRefresh();
          },
        ),
        _buildMenuCard(
          title: "Pusat Bantuan",
          iconPath: "assets/images/icon/technical-support.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: () {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.info,
              title: 'Info',
              desc: 'Fitur Pusat Bantuan Akan Segera Hadir!',
              btnOkOnPress: () {},
            ).show();
          },
        ),
        _buildMenuCard(
          title: "Tentang Aplikasi",
          iconPath: "assets/images/icon/information.png",
          themeColor: const Color.fromARGB(255, 6, 146, 146),
          onTap: () {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.info,
              title: 'Info',
              desc:
                  'LaporBersih v1.0.0\nDinas Lingkungan Hidup Kota Bandar Lampung',
              btnOkOnPress: () {},
            ).show();
          },
        ),
        _buildMenuCard(
          title: "Keluar Akun",
          iconPath: "assets/images/icon/logout.png",
          themeColor: const Color(0xFFD32F2F),
          isLogout: true,
          onTap: _prosesKeluarAkun,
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
