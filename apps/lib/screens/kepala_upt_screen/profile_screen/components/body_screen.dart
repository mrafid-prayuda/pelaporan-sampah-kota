import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/screens/kepala_upt_screen/profile_screen/components/component_menu_profile.dart'
    show ComponentMenuProfileKepalaUPT;

class BodyProfileKepalaUPT extends StatefulWidget {
  const BodyProfileKepalaUPT({super.key});

  @override
  State<BodyProfileKepalaUPT> createState() => _BodyProfileKepalaUPTState();
}

class _BodyProfileKepalaUPTState extends State<BodyProfileKepalaUPT> {
  String namaLengkap = "Memuat...";
  String email = "Memuat...";
  String fotoProfile = "assets/images/icon/profile.png";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // ==========================================
  // TARIK DATA DARI KOPER (MEMORI HP)
  // ==========================================
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      namaLengkap = prefs.getString('nama_lengkap') ?? "Tanpa Nama";
      email = prefs.getString('email') ?? "Tanpa Email";
      String? foto = prefs.getString('foto_profile');
      if (foto != null && foto.isNotEmpty) {
        fotoProfile = foto;
      }
    });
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
              // FIX BUG: Tampilkan Foto dari Assets
              backgroundImage: AssetImage(fotoProfile),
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
                  child: Text(
                    namaLengkap, // NAMA DINAMIS
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.fade,
                    style: text18blackBold,
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  child: Text(
                    email, // EMAIL DINAMIS
                    style: text14cyanBold,
                  ),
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
          // MENU BAWAH
          const Expanded(child: ComponentMenuProfileKepalaUPT()),
        ],
      ),
    );
  }
}
