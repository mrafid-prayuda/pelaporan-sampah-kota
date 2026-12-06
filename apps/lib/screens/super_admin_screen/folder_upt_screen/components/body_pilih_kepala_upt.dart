import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/screens/super_admin_screen/dashboard_super_admin.dart';

class BodyPilihKepalaUpt extends StatefulWidget {
  const BodyPilihKepalaUpt({super.key});

  @override
  State<BodyPilihKepalaUpt> createState() => _BodyPilihKepalaUptState();
}

class _BodyPilihKepalaUptState extends State<BodyPilihKepalaUpt> {
  TextEditingController idController = TextEditingController();
  bool isLoading = false;
  Map<String, dynamic>? foundKepalaUpt;
  bool isSelected = false;

  Future<void> cariIdKepalaUpt() async {
    if (idController.text.isEmpty) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        animType: AnimType.bottomSlide,
        title: 'Perhatian',
        desc: 'ID Kepala UPT tidak boleh kosong!',
        btnOkColor: Colors.orange,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    setState(() {
      isLoading = true;
    });

    // ==========================================
    // BYPASS TESTING UI SEMENTARA (Anggap API sukses jika ID = 123)
    // Nanti dihapus kalau API NodeJS Tahap 3 udah jadi
    if (idController.text == '123') {
      await Future.delayed(const Duration(seconds: 1)); // Efek loading
      setState(() {
        isLoading = false;
        foundKepalaUpt = {
          '_id': 'dummy_id_123',
          'id_pegawai': '112233445061',
          'nama_lengkap': 'Fernando Juliansyah',
          'role': 'kepala_upt',
        };
      });
      return;
    }
    // ==========================================

    try {
      final url = Uri.parse(
        '${ApiService.baseUrl}/superadmin/cari-kepala-upt/${idController.text}',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          foundKepalaUpt = data;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          title: 'Tidak Ditemukan',
          desc:
              'Akun dengan ID tersebut tidak ditemukan atau bukan Kepala UPT.',
          btnOkColor: Colors.red,
          btnOkOnPress: () {},
        ).show();
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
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
  }

  Future<void> simpanSemuaData(Map<String, dynamic> arguments) async {
    // ==========================================
    // BYPASS TESTING UI SEMENTARA
    if (idController.text == '123') {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        dismissOnTouchOutside: false,
        dismissOnBackKeyPress: false,
        title: 'Berhasil!',
        desc: 'Folder UPT Berhasil Dibuat!',
        btnOkText: 'Lanjutkan',
        btnOkColor: const Color(0xFF00838F),
        btnOkOnPress: () {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const DashboardSuperAdminScreen(initialIndex: 2),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
              transitionDuration: const Duration(milliseconds: 500),
            ),
          );
        },
      ).show();
      return;
    }
    // ==========================================

    try {
      final url = Uri.parse('${ApiService.baseUrl}/superadmin/tambah-upt');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama_upt': arguments['nama_upt'],
          'alamat_upt': arguments['alamat_upt'],
          'kepala_upt_id': foundKepalaUpt!['_id'],
        }),
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Berhasil!',
          desc: 'Folder UPT Berhasil Dibuat!',
          btnOkText: 'Lanjutkan',
          btnOkColor: const Color(0xFF00838F),
          btnOkOnPress: () {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const DashboardSuperAdminScreen(initialIndex: 2),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                transitionDuration: const Duration(milliseconds: 500),
              ),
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
          desc: 'Terjadi kesalahan saat menyimpan data UPT.',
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
  }

  Widget _buildResultBox(Map<String, dynamic> arguments) {
    return Container(
      margin: const EdgeInsets.only(top: 25),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: whiteColor, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              "Daftar Kepala UPT Terpilih",
              style: text14WhiteBold.copyWith(fontSize: 14),
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: whiteColor, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        foundKepalaUpt!['nama_lengkap'] ?? 'Tanpa Nama',
                        style: text14WhiteBold.copyWith(fontSize: 15),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        foundKepalaUpt!['id_pegawai'] ?? '-',
                        style: text14WhiteBold.copyWith(
                          color: Colors.cyanAccent,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () {
                    setState(() {
                      foundKepalaUpt = null;
                      isSelected = false;
                      idController.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: whiteColor,
                      size: 24,
                    ),
                  ),
                ),
                if (!isSelected) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: () {
                      setState(() {
                        isSelected = true;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00838F),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: whiteColor,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isSelected) ...[
            const SizedBox(height: 10),
            const Divider(color: whiteColor, thickness: 1),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () => simpanSemuaData(arguments),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Simpan Semua Data",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Menangkap data Nama UPT dan Alamat UPT dari layar sebelumnya
    final arguments =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
        {};

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Custom
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 30),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_circle_left_outlined,
                      color: whiteColor,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Text(
                    "Pilih Kepala UPT",
                    style: text16WhiteBold.copyWith(fontSize: 18),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 13, bottom: 5),
              child: const Text("ID Kepala UPT", style: text14WhiteBold),
            ),
            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              child: TextFormField(
                controller: idController,
                enabled: foundKepalaUpt == null,
                cursorColor: whiteColor,
                style: text14WhiteBold,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Masukkan ID...',
                  hintStyle: text14WhiteBold.copyWith(color: Colors.white54),
                  prefixIcon: Container(
                    margin: const EdgeInsets.only(left: 5),
                    child: const Icon(
                      Icons.assignment_rounded,
                      size: 26,
                      color: cyanColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: whiteColor, width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: goldColor, width: 2),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.5),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              child: SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: foundKepalaUpt == null ? cariIdKepalaUpt : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007B7B),
                    disabledBackgroundColor: const Color(
                      0xFF00838F,
                    ).withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: whiteColor,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Cari ID",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
            if (foundKepalaUpt != null) _buildResultBox(arguments),
          ],
        ),
      ),
    );
  }
}
