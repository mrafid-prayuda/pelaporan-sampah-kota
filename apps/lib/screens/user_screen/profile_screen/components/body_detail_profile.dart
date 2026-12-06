import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyDetailProfileUser extends StatefulWidget {
  const BodyDetailProfileUser({super.key});

  @override
  State<BodyDetailProfileUser> createState() => _BodyDetailProfileUserState();
}

class _BodyDetailProfileUserState extends State<BodyDetailProfileUser> {
  String namaLengkap = "Memuat...";
  String email = "Memuat...";
  String noHandphone = "Memuat...";
  String jenisKelamin = "Memuat...";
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
      email = prefs.getString('email') ?? 'Tidak Ada Email';
      noHandphone = prefs.getString('no_handphone') ?? 'Belum Ditambahkan';
      jenisKelamin = prefs.getString('jenis_kelamin') ?? 'Belum Diatur';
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

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: greyColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.assignment_rounded, color: cyanColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: text14WhiteBold,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_circle_left_outlined,
                    color: whiteColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                const Text(
                  "Detail Profil Saya",
                  style: TextStyle(
                    color: whiteColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 25),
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

                  // --- BOX UTAMA DETAIL PROFILE ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            namaLengkap,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: cyanAccent,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(color: whiteColor, thickness: 1.5),
                        const SizedBox(height: 15),
                        _buildDetailItem("Alamat Email", email),
                        _buildDetailItem("No Handphone", noHandphone),
                        _buildDetailItem("Jenis Kelamin", jenisKelamin),
                        const SizedBox(height: 5),
                        const Divider(color: whiteColor, thickness: 1.5),
                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () async {
                              final result = await Navigator.pushNamed(
                                context,
                                '/edit-profile-pengguna',
                              );
                              if (result == true) {
                                _loadUserData();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: whiteColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              "Edit Profile",
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
