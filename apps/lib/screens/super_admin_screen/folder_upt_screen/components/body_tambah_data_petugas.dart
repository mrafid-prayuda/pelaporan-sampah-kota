import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyTambahDataPetugas extends StatefulWidget {
  const BodyTambahDataPetugas({super.key});

  @override
  State<BodyTambahDataPetugas> createState() => _BodyTambahDataPetugasState();
}

class _BodyTambahDataPetugasState extends State<BodyTambahDataPetugas> {
  TextEditingController idController = TextEditingController();
  bool isLoading = false;
  List<Map<String, dynamic>> listPetugas = [];

  bool get hasPending => listPetugas.any((p) => p['isConfirmed'] == false);
  bool get hasConfirmed => listPetugas.any((p) => p['isConfirmed'] == true);

  Future<void> cariIdPetugas() async {
    if (idController.text.isEmpty) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        animType: AnimType.bottomSlide,
        title: 'Perhatian',
        desc: 'ID Petugas tidak boleh kosong!',
        btnOkColor: Colors.orange,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    bool isAlreadyAdded = listPetugas.any(
      (p) => p['id_pegawai'].toString() == idController.text,
    );

    if (isAlreadyAdded) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.info,
        animType: AnimType.bottomSlide,
        title: 'Sudah Ada',
        desc: 'Petugas dengan ID ini sudah ada di dalam daftar terpilih.',
        btnOkColor: Colors.blue,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final url = Uri.parse(
        '${ApiService.baseUrl}/superadmin/cari-petugas/${idController.text}',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          listPetugas.add({
            '_id': data['_id'],
            'id_pegawai': data['id_pegawai'],
            'nama_lengkap': data['nama_lengkap'],
            'isConfirmed': false,
          });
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
          desc: 'Akun tidak ditemukan atau sedang bertugas di UPT lain.',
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

  void konfirmasiPetugas(int index) {
    setState(() {
      listPetugas[index]['isConfirmed'] = true;
      idController.clear();
    });
  }

  void hapusPetugas(int index) {
    setState(() {
      bool wasPending = !listPetugas[index]['isConfirmed'];
      listPetugas.removeAt(index);
      if (wasPending) {
        idController.clear();
      }
    });
  }

  Future<void> simpanSemuaData(String uptId) async {
    List<String> confirmedIds = listPetugas
        .where((p) => p['isConfirmed'] == true)
        .map((p) => p['_id'].toString())
        .toList();

    try {
      final url = Uri.parse(
        '${ApiService.baseUrl}/superadmin/tambah-petugas-massal',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'upt_id': uptId, 'petugas_ids': confirmedIds}),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Berhasil!',
          desc: 'Semua petugas berhasil ditambahkan ke UPT!',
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
          desc: 'Terjadi kesalahan saat menyimpan data.',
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

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments;
    String uptId = '';
    if (args != null && args is Map<String, dynamic>) {
      uptId = args['_id'] ?? '';
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 30),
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
                    "Tambah Daftar Petugas",
                    style: text16WhiteBold.copyWith(fontSize: 18),
                  ),
                ],
              ),
            ),
            const Text("ID Petugas", style: text13WhiteBold),
            const SizedBox(height: 8),
            TextFormField(
              controller: idController,
              enabled: !hasPending,
              cursorColor: whiteColor,
              style: text14WhiteBold,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Masukkan ID...',
                hintStyle: text14WhiteBold.copyWith(color: Colors.white54),
                prefixIcon: const Icon(
                  Icons.assignment_ind_rounded,
                  size: 24,
                  color: whiteColor,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 1.5),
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
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: hasPending ? null : cariIdPetugas,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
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
            if (listPetugas.isNotEmpty)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 25, bottom: 20),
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
                          "Daftar Petugas Terpilih",
                          style: text14WhiteBold.copyWith(fontSize: 15),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Expanded(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: listPetugas.length,
                          itemBuilder: (context, index) {
                            final petugas = listPetugas[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: whiteColor,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          petugas['nama_lengkap'],
                                          style: text14WhiteBold.copyWith(
                                            fontSize: 14,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          petugas['id_pegawai'],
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
                                    onTap: () => hapusPetugas(index),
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
                                  if (!petugas['isConfirmed']) ...[
                                    const SizedBox(width: 10),
                                    InkWell(
                                      onTap: () => konfirmasiPetugas(index),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00838F),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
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
                            );
                          },
                        ),
                      ),
                      if (hasConfirmed) ...[
                        const SizedBox(height: 10),
                        const Divider(color: whiteColor, thickness: 1),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => simpanSemuaData(uptId),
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
                ),
              ),
          ],
        ),
      ),
    );
  }
}
