import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/components/text_format.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/service/api_service.dart'; // <--- WAJIB IMPORT INI BUAT BASE URL
import 'package:apps/screens/admin_screen/profile/components/component_menu_profile.dart'
    show ComponentMenuProfileAdmin;

class BodyProfileAdmin extends StatefulWidget {
  const BodyProfileAdmin({super.key});

  @override
  State<BodyProfileAdmin> createState() => _BodyProfileAdminState();
}

class _BodyProfileAdminState extends State<BodyProfileAdmin> {
  String namaLengkap = "Memuat...";
  String emailUser = "Memuat...";
  String fotoProfile = "assets/images/icon/profile.png"; // <--- Variabel Foto

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      namaLengkap = prefs.getString('nama_lengkap') ?? 'Tanpa Nama';
      emailUser = prefs.getString('email') ?? 'Tanpa Email';
      // Ambil foto profile dari memori
      fotoProfile =
          prefs.getString('foto_profile') ?? 'assets/images/icon/profile.png';
    });
  }

  // ==========================================
  // LOGIKA PEMBACA FOTO PROFILE DINAMIS
  // ==========================================
  ImageProvider _getProfileImageProvider(String path) {
    if (path.startsWith('assets/')) {
      return AssetImage(path);
    } else if (path.startsWith('http')) {
      return NetworkImage(path);
    } else {
      final serverBaseUrl = ApiService.baseUrl.replaceAll('/api', '');
      return NetworkImage('$serverBaseUrl/public/uploads/$path');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const SizedBox(height: 30),
          Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            child: const HeadersApp(),
          ),

          // ==========================================
          // FOTO AVATAR DINAMIS
          // ==========================================
          Container(
            margin: const EdgeInsets.symmetric(vertical: 25),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 65,
              backgroundColor: const Color(0xFFADC8FF),
              backgroundImage: _getProfileImageProvider(fotoProfile),
              onBackgroundImageError: (exception, stackTrace) {
                debugPrint("Gagal memuat foto profile: $exception");
              },
            ),
          ),

          Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(),
                  child: Text(
                    namaLengkap,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.fade,
                    style: text18blackBold,
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(),
                  child: Text(emailUser, style: text14cyanBold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            margin: const EdgeInsets.only(left: 20, bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(width: 4, height: 18, color: goldenColor),
                Container(
                  margin: const EdgeInsets.only(left: 10),
                  child: const Text(
                    "Silahkan Pilih Menu",
                    style: text14WhiteBold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: ComponentMenuProfileAdmin(onRefresh: _loadUserData)),
        ],
      ),
    );
  }
}
