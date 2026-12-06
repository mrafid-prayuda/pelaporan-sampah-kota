import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyDetailAkunPegawai extends StatefulWidget {
  const BodyDetailAkunPegawai({super.key});

  @override
  State<BodyDetailAkunPegawai> createState() => _BodyDetailAkunPegawaiState();
}

class _BodyDetailAkunPegawaiState extends State<BodyDetailAkunPegawai> {
  Future<void> _hapusAkun(String id) async {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Anda Yakin?',
      desc: 'Yakin ingin menghapus Akun ini secara permanen?',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Lanjutkan',
      btnOkColor: const Color(0xFFE53935),
      btnOkOnPress: () async {
        try {
          final url = Uri.parse('${ApiService.baseUrl}/superadmin/akun/$id');
          final response = await http.delete(url);

          if (response.statusCode == 200) {
            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.bottomSlide,
              dismissOnTouchOutside: false,
              dismissOnBackKeyPress: false,
              title: 'Berhasil',
              desc: 'Akun berhasil dihapus!',
              btnOkText: 'Selesai',
              btnOkColor: const Color(0xFF00838F),
              btnOkOnPress: () {
                Navigator.pop(context, true);
              },
            ).show();
          } else {
            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              animType: AnimType.bottomSlide,
              title: 'Gagal',
              desc: 'Terjadi kesalahan saat menghapus data.',
              btnOkOnPress: () {},
              btnOkColor: Colors.red,
            ).show();
          }
        } catch (e) {
          if (!mounted) return;
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.bottomSlide,
            title: 'Error',
            desc: 'Tidak dapat terhubung ke server.',
            btnOkOnPress: () {},
            btnOkColor: Colors.red,
          ).show();
        }
      },
    ).show();
  }

  Widget _buildFieldBox(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text14WhiteBold),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(value, style: text14WhiteBold),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final fotoProfile = user['foto_profile'] ?? 'assets/images/icon/man.png';
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 15, right: 15),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context, false),
                  child: const Icon(
                    Icons.arrow_circle_left_outlined,
                    color: whiteColor,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 15),
                Text(
                  "Detail Profil",
                  style: text16WhiteBold.copyWith(fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.transparent, width: 2),
            ),
            child: CircleAvatar(
              radius: 55,
              backgroundColor: const Color(0xFFCBE4F9),
              backgroundImage: AssetImage(fotoProfile),
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 1.5),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      user['id_pegawai'] ?? '-',
                      style: text16WhiteBold.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: whiteColor, thickness: 1),
                    const SizedBox(height: 10),
                    _buildFieldBox("Nama Lengkap", user['nama_lengkap'] ?? '-'),
                    _buildFieldBox("Alamat Email", user['email'] ?? '-'),
                    _buildFieldBox(
                      "No. Handphone",
                      user['no_handphone'] ?? '-',
                    ),
                    _buildFieldBox(
                      "Jenis Kelamin",
                      user['jenis_kelamin'] ?? '-',
                    ),
                    _buildFieldBox("Jabatan", user['jabatan'] ?? '-'),
                    const Divider(color: whiteColor, thickness: 1),
                    const SizedBox(height: 5),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: () => _hapusAkun(user['_id']),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            "Hapus Akun",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
