import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyDetailPegawaiUPT extends StatefulWidget {
  const BodyDetailPegawaiUPT({super.key});

  @override
  State<BodyDetailPegawaiUPT> createState() => _BodyDetailPegawaiUPTState();
}

class _BodyDetailPegawaiUPTState extends State<BodyDetailPegawaiUPT> {
  Future<void> _hapusDariUpt(String idPegawaiDb) async {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Anda Yakin?',
      desc: 'Yakin ingin menghapus pegawai ini dari UPT?',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Lanjutkan',
      btnOkColor: const Color(0xFFE53935),
      btnOkOnPress: () async {
        try {
          final url = Uri.parse(
            '${ApiService.baseUrl}/superadmin/remove-pegawai-upt/$idPegawaiDb',
          );
          final response = await http.put(url);

          if (response.statusCode == 200) {
            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.bottomSlide,
              dismissOnTouchOutside: false,
              dismissOnBackKeyPress: false,
              title: 'Berhasil',
              desc: 'Pegawai berhasil dihapus dari UPT!',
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

  Widget _buildFieldBox(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text14WhiteBold),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: whiteColor, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.assignment_rounded, color: cyanColor, size: 20),
              const SizedBox(width: 10),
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
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
        {};
    final user = args['user'] ?? {};
    final namaUpt = args['nama_upt'] ?? 'UPT';

    final fotoProfile =
        user['foto_profile'] ?? 'assets/images/icon/profile.png';
    final jabatanDisplay = (user['role'] == 'kepala_upt')
        ? 'Kepala UPT'
        : 'Petugas Lapangan';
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
                  "Detail Akun",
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
                      style: text16WhiteBold.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 5),
                    Divider(
                      color: whiteColor,
                      thickness: 2,
                      radius: BorderRadius.circular(15),
                    ),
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
                    _buildFieldBox("Jabatan", jabatanDisplay),
                    _buildFieldBox("Asal UPT", namaUpt),
                    const Divider(color: whiteColor, thickness: 1),
                    const SizedBox(height: 10),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15),
                      child: SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: () => _hapusDariUpt(user['_id']),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            "Hapus dari UPT",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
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
