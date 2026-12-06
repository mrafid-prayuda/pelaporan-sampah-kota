import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyAdminKirimLaporanUpt extends StatefulWidget {
  const BodyAdminKirimLaporanUpt({super.key});

  @override
  State<BodyAdminKirimLaporanUpt> createState() =>
      _BodyAdminKirimLaporanUptState();
}

class _BodyAdminKirimLaporanUptState extends State<BodyAdminKirimLaporanUpt> {
  Map<String, dynamic> laporanData = {};
  List<dynamic> listUpt = [];
  List<dynamic> filteredUpt = [];

  Set<String> selectedUptIds = {};

  bool isLoading = true;
  bool isKirimLoading = false;
  bool isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        laporanData = args as Map<String, dynamic>;
      }
      fetchDataUpt();
      isInit = true;
    }
  }

  Future<void> fetchDataUpt() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse('${ApiService.baseUrl}/superadmin/upt');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          listUpt = jsonDecode(response.body);
          filteredUpt = listUpt;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _runFilter(String enteredKeyword) {
    List<dynamic> results = [];
    if (enteredKeyword.isEmpty) {
      results = listUpt;
    } else {
      results = listUpt.where((upt) {
        final name = (upt['nama_upt'] ?? '').toString().toLowerCase();
        return name.contains(enteredKeyword.toLowerCase());
      }).toList();
    }
    setState(() => filteredUpt = results);
  }

  void _toggleSelection(String uptId) {
    setState(() {
      if (selectedUptIds.contains(uptId)) {
        selectedUptIds.remove(uptId);
      } else {
        selectedUptIds.add(uptId);
      }
    });
  }

  Future<void> _prosesKirimLaporan() async {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      title: 'Konfirmasi Pengiriman',
      desc:
          'Yakin ingin menugaskan laporan ini ke ${selectedUptIds.length} UPT yang dipilih?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, benar',
      btnCancelColor: Colors.grey,
      btnOkColor: cyanColor,
      btnCancelOnPress: () {},
      btnOkOnPress: () async {
        setState(() => isKirimLoading = true);
        try {
          final url = Uri.parse(
            '${ApiService.baseUrl}/laporan/${laporanData['_id']}/forward',
          );
          final response = await http.put(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'upt_ids': selectedUptIds.toList()}),
          );

          if (response.statusCode == 200) {
            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.bottomSlide,
              dismissOnTouchOutside: false,
              dismissOnBackKeyPress: false,
              title: 'Berhasil',
              desc: 'Laporan berhasil dikirimkan ke UPT terpilih!',
              btnOkText: 'Selesai',
              btnOkColor: const Color(0xFF00838F),
              btnOkOnPress: () {
                Navigator.pop(context, true);
              },
            ).show();
          } else {
            _showError("Gagal mengirim laporan ke UPT.");
          }
        } catch (e) {
          _showError("Terjadi kesalahan jaringan.");
        }
        setState(() => isKirimLoading = false);
      },
    ).show();
  }

  void _showError(String msg) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      title: 'Error',
      desc: msg,
      btnOkColor: Colors.red,
      btnOkOnPress: () {},
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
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
                    const Text(
                      'Kirim Laporan ke UPT',
                      style: TextStyle(
                        color: whiteColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 35),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    Container(width: 4, height: 18, color: goldColor),
                    const SizedBox(width: 10),
                    const Text("Daftar Semua UPT", style: text14WhiteBold),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: whiteColor, width: 1),
                        ),
                        child: TextField(
                          style: text14WhiteBold,
                          cursorColor: whiteColor,
                          onChanged: (value) => _runFilter(value),
                          decoration: InputDecoration(
                            hintText: 'Cari Nama UPT...',
                            hintStyle: text14WhiteBold.copyWith(
                              color: Colors.white54,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: Color(0xFF069292),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.library_books_rounded,
                          color: whiteColor,
                          size: 35,
                        ),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: cyanAccent),
                      )
                    : filteredUpt.isEmpty
                    ? const Center(
                        child: Text(
                          "Folder UPT Tidak Ditemukan!",
                          style: TextStyle(
                            color: Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(
                          left: 15,
                          right: 15,
                          bottom: 150,
                        ),
                        itemCount: filteredUpt.length,
                        itemBuilder: (context, index) {
                          final upt = filteredUpt[index];
                          String uptId = upt['_id'];
                          bool isSelected = selectedUptIds.contains(uptId);
                          String namaUpt = upt['nama_upt'] ?? 'Nama UPT';
                          String kepalaUpt = upt['kepala_upt_id'] != null
                              ? upt['kepala_upt_id']['nama_lengkap']
                              : 'Belum Ada';
                          String alamatUpt =
                              upt['alamat_upt'] ?? 'Alamat tidak diketahui';
                          int jumlahPetugas = upt['jumlah_petugas'] ?? 0;
                          return GestureDetector(
                            onTap: () => _toggleSelection(uptId),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              margin: const EdgeInsets.only(bottom: 15),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? cyanColor.withOpacity(0.15)
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected ? cyanAccent : whiteColor,
                                  width: isSelected ? 2.5 : 1.5,
                                ),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: cyanAccent.withOpacity(0.3),
                                          blurRadius: 10,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          namaUpt,
                                          style: text16WhiteBold.copyWith(
                                            fontSize: 16,
                                          ),
                                        ),
                                        Icon(
                                          isSelected
                                              ? Icons.check_circle_rounded
                                              : Icons.info_outline_rounded,
                                          color: isSelected
                                              ? cyanAccent
                                              : cyanAccent,
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Text(
                                          "Kepala UPT : ",
                                          style: text12WhiteBold.copyWith(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        Text(
                                          kepalaUpt,
                                          style: text12WhiteBold.copyWith(
                                            color: cyanAccent,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    const Divider(
                                      color: whiteColor,
                                      thickness: 1.5,
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Image.asset(
                                          'assets/images/icon/pin.png',
                                          width: 18,
                                          height: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            alamatUpt,
                                            style: text12WhiteBold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/icon/sim.png',
                                          width: 18,
                                          height: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          "$jumlahPetugas",
                                          style: text12WhiteBold.copyWith(
                                            color: cyanAccent,
                                          ),
                                        ),
                                        const Text(
                                          " Petugas Kebersihan",
                                          style: text12WhiteBold,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutBack,
            bottom: selectedUptIds.isNotEmpty ? 0 : -150,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: const BoxDecoration(
                color: silverColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${selectedUptIds.length} UPT Dipilih",
                    style: const TextStyle(
                      color: tealColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: isKirimLoading ? null : _prosesKirimLaporan,
                      icon: isKirimLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: whiteColor,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.assignment_turned_in,
                              color: whiteColor,
                            ),
                      label: Text(
                        isKirimLoading ? "Memproses..." : "Kirimkan Laporan",
                        style: const TextStyle(
                          color: whiteColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tealColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
