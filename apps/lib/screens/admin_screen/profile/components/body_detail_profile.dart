import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyDetailProfileAdmin extends StatefulWidget {
  const BodyDetailProfileAdmin({super.key});

  @override
  State<BodyDetailProfileAdmin> createState() => _BodyDetailProfileAdminState();
}

class _BodyDetailProfileAdminState extends State<BodyDetailProfileAdmin> {
  // Variabel penampung data
  String idPegawai = 'Memuat...';
  String namaLengkap = 'Memuat...';
  String email = 'Memuat...';
  String noHp = 'Belum Ditambahkan';
  String jenisKelamin = 'Belum Diatur';
  String jabatan = 'Memuat...';
  String fotoProfile = 'assets/images/icon/profile.png';

  @override
  void initState() {
    super.initState();
    _loadDataProfile();
  }

  Future<void> _loadDataProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      idPegawai = prefs.getString('id_pegawai') ?? '0000000000';
      namaLengkap = prefs.getString('nama_lengkap') ?? 'Tanpa Nama';
      email = prefs.getString('email') ?? 'Tanpa Email';

      String roleRaw = prefs.getString('role') ?? 'admin';
      jabatan = roleRaw == 'super_admin' ? 'Master Key Developer' : 'Admin DLH';

      noHp = prefs.getString('no_handphone') ?? 'Belum Ditambahkan';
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

  void _showDevDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.bottomSlide,
      title: 'Info',
      desc: 'Fitur Edit Profile Admin DLH Akan Segera Hadir!',
      btnOkOnPress: () {},
      btnOkColor: const Color(0xFF00838F),
    ).show();
  }

  Widget _buildFieldBox(String label, String value) {
    bool isEmptyValue =
        (value == 'Belum Ditambahkan' || value == 'Belum Diatur');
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
              if (isEmptyValue)
                const Icon(
                  Icons.arrow_circle_right_outlined,
                  color: whiteColor,
                  size: 24,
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
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            idPegawai,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: cyanAccent,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Divider(
                          color: whiteColor,
                          thickness: 2,
                          radius: BorderRadius.circular(15),
                        ),
                        const SizedBox(height: 10),
                        _buildFieldBox("Nama Lengkap", namaLengkap),
                        _buildFieldBox("Alamat Email", email),
                        _buildFieldBox("No. Handphone", noHp),
                        _buildFieldBox("Jenis Kelamin", jenisKelamin),
                        _buildFieldBox("Jabatan", jabatan),
                        Divider(
                          color: whiteColor,
                          thickness: 2,
                          radius: BorderRadius.circular(20),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 15),
                          child: SizedBox(
                            width: double.infinity,
                            height: 45,
                            child: ElevatedButton(
                              onPressed: _showDevDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4A017),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.edit_square,
                                    color: whiteColor,
                                    size: 22,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Edit Akun",
                                    style: TextStyle(
                                      color: whiteColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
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
