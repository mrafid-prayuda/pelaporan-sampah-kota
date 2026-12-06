import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/screens/auth/login_screen.dart';

class ComponentDetailProfileSuperAdmin extends StatefulWidget {
  const ComponentDetailProfileSuperAdmin({super.key});

  @override
  State<ComponentDetailProfileSuperAdmin> createState() =>
      _ComponentDetailProfileSuperAdminState();
}

class _ComponentDetailProfileSuperAdminState
    extends State<ComponentDetailProfileSuperAdmin> {
  String userId = '';
  String idPegawai = 'Memuat...';
  String namaLengkap = 'Memuat...';
  String email = 'Memuat...';
  String noHp = 'Belum Ditambahkan';
  String jenisKelamin = 'Belum Diatur';
  String jabatan = 'Memuat...';

  @override
  void initState() {
    super.initState();
    _loadDataProfile();
  }

  Future<void> _loadDataProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('userId') ?? '';
      idPegawai = prefs.getString('id_pegawai') ?? '010101090901';
      namaLengkap = prefs.getString('nama_lengkap') ?? 'Tanpa Nama';
      email = prefs.getString('email') ?? 'Tanpa Email';
      String roleRaw = prefs.getString('role') ?? 'super_admin';
      if (roleRaw == 'super_admin') {
        jabatan = 'Master Key Developer';
      } else {
        jabatan = 'Admin Lapangan';
      }
      String? cachedHp = prefs.getString('no_handphone');
      String? cachedJk = prefs.getString('jenis_kelamin');
      if (cachedHp != null && cachedHp.isNotEmpty) {
        noHp = cachedHp;
      }
      if (cachedJk != null && cachedJk.isNotEmpty) {
        jenisKelamin = cachedJk;
      }
    });
  }

  void _showDevDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: true,
      dismissOnBackKeyPress: true,
      title: 'Dalam Pengembangan',
      desc: 'Fitur Edit Akun Masih Dalam Pengembangan!',
      btnOkText: 'Oke',
      btnOkColor: const Color(0xFF00838F),
      btnOkOnPress: () {},
    ).show();
  }

  Future<void> _hapusAkunSaya() async {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Hapus Akun Permanen?',
      desc:
          'Yakin ingin menghapus Akun Anda? Proses ini tidak dapat dibatalkan dan Anda akan keluar dari aplikasi.',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Hapus',
      btnOkColor: const Color(0xFFE53935),
      btnOkOnPress: () async {
        try {
          final url = Uri.parse(
            '${ApiService.baseUrl}/superadmin/akun/$userId',
          );
          final response = await http.delete(url);
          if (response.statusCode == 200) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.clear();

            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.bottomSlide,
              dismissOnTouchOutside: false,
              dismissOnBackKeyPress: false,
              title: 'Berhasil',
              desc: 'Akun Anda telah berhasil dihapus.',
              btnOkText: 'Keluar',
              btnOkColor: const Color(0xFF00838F),
              btnOkOnPress: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ).show();
          } else {
            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              animType: AnimType.bottomSlide,
              title: 'Gagal',
              desc: 'Terjadi kesalahan saat menghapus data akun.',
              btnOkColor: Colors.red,
              btnOkOnPress: () {},
            ).show();
          }
        } catch (e) {
          if (!mounted) return;
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.bottomSlide,
            title: 'Error Jaringan',
            desc: 'Tidak dapat terhubung ke server.',
            btnOkColor: Colors.red,
            btnOkOnPress: () {},
          ).show();
        }
      },
    ).show();
  }

  Widget _buildFieldBox(
    String label,
    String value, {
    bool isActionable = false,
  }) {
    bool isEmptyValue =
        (value == 'Belum Ditambahkan' || value == 'Belum Diatur');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text14WhiteBold),
        const SizedBox(height: 8),
        InkWell(
          onTap: (isActionable && isEmptyValue) ? _showDevDialog : null,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: whiteColor, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_rounded,
                  color: cyanColor,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value,
                    style: text14WhiteBold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isActionable && isEmptyValue)
                  const Icon(
                    Icons.arrow_circle_right_outlined,
                    color: whiteColor,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: <Widget>[
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 15),
          padding: const EdgeInsets.only(top: 15),
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor, width: 2),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                alignment: Alignment.center,
                child: Text(
                  idPegawai,
                  textAlign: TextAlign.center,
                  style: text16WhiteBold.copyWith(fontSize: 18),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                child: Divider(
                  color: whiteColor,
                  thickness: 2,
                  radius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    _buildFieldBox("Nama Lengkap", namaLengkap),
                    _buildFieldBox("Alamat Email", email),
                    _buildFieldBox("No. Handphone", noHp, isActionable: true),
                    _buildFieldBox(
                      "Jenis Kelamin",
                      jenisKelamin,
                      isActionable: true,
                    ),
                    _buildFieldBox("Jabatan", jabatan),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                child: Divider(
                  color: whiteColor,
                  thickness: 2,
                  radius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                alignment: Alignment.center,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _hapusAkunSaya,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Hapus Akun",
                      style: TextStyle(
                        fontSize: 14,
                        color: whiteColor,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      ],
    );
  }
}
