import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/screens/user_screen/profile_screen/components/component_menu_profile.dart'
    show ComponentMenuProfile;

class BodyUserProfile extends StatefulWidget {
  const BodyUserProfile({super.key});

  @override
  State<BodyUserProfile> createState() => _BodyUserProfileState();
}

class _BodyUserProfileState extends State<BodyUserProfile> {
  String namaLengkap = "Memuat...";
  String email = "Memuat...";
  String fotoProfile = "assets/images/icon/profile.png";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      namaLengkap = prefs.getString('nama_lengkap') ?? 'Tanpa Nama';
      email = prefs.getString('email') ?? 'Tidak ada email';
      fotoProfile =
          prefs.getString('foto_profile') ?? 'assets/images/icon/profile.png';
    });
  }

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
            margin: const EdgeInsets.symmetric(horizontal: 15),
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
                  child: Text(email, style: text14cyanBold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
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
                    style: text16WhiteBold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: ComponentMenuProfile(onRefresh: _loadUserData)),
        ],
      ),
    );
  }
}
