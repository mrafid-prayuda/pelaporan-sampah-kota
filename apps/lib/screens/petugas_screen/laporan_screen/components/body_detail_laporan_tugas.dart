import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyDetailLaporanTugasPetugas extends StatefulWidget {
  const BodyDetailLaporanTugasPetugas({super.key});

  @override
  State<BodyDetailLaporanTugasPetugas> createState() =>
      _BodyDetailLaporanTugasPetugasState();
}

class _BodyDetailLaporanTugasPetugasState
    extends State<BodyDetailLaporanTugasPetugas> {
  Map<String, dynamic> tugasData = {};
  bool isInit = false;
  String currentStatus = 'baru';
  final TextEditingController _catatanController = TextEditingController();
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        tugasData = args;
        currentStatus = tugasData['status']?.toString().toLowerCase() ?? 'baru';
        _loadMyIndividualStatus();
      }
      isInit = true;
    }
  }

  Future<void> _loadMyIndividualStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final myUserId = prefs.getString('userId');
    if (myUserId != null && tugasData['petugas'] != null) {
      for (var p in tugasData['petugas']) {
        var pObj = p['id_petugas'];
        if (pObj != null) {
          String pId = pObj is Map ? pObj['_id'].toString() : pObj.toString();
          if (pId == myUserId) {
            if (mounted) {
              setState(() {
                String st =
                    p['status_tugas']?.toString().toLowerCase() ?? 'baru';
                if (st == 'menunggu') {
                  currentStatus = 'ditugaskan';
                } else {
                  currentStatus = st;
                }
              });
            }
            break;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<bool> _updateStatusToBackend(
    String newStatus, {
    String? catatan,
  }) async {
    setState(() => _isLoading = true);
    final idLaporan = tugasData['_id'] ?? tugasData['id'];
    if (idLaporan == null) {
      setState(() => _isLoading = false);
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Error ID',
        desc: 'ID Laporan tidak ditemukan!',
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
      return false;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      final url = Uri.parse('${ApiService.baseUrl}/laporan/$idLaporan/status');
      Map<String, dynamic> bodyData = {
        'status': newStatus,
        'id_petugas': userId,
      };
      if (catatan != null && catatan.isNotEmpty) {
        bodyData['catatan_petugas'] = catatan;
      }
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bodyData),
      );
      setState(() => _isLoading = false);
      if (response.statusCode == 200) {
        return true;
      } else {
        if (!mounted) return false;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          title: 'Gagal Update',
          desc: 'Terjadi kesalahan saat mengupdate status.',
          btnOkColor: Colors.red,
          btnOkOnPress: () {},
        ).show();
        return false;
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return false;
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Error Jaringan',
        desc: 'Tidak dapat terhubung ke server.',
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
      return false;
    }
  }

  void _showKonfirmasiTugas() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.bottomSlide,
      title: 'Konfirmasi Tugas',
      desc: 'Yakin ingin mengonfirmasi dan menerima Tugas ini?',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Konfirmasi',
      btnOkColor: const Color(0xFF00B050),
      btnOkOnPress: () async {
        bool isSuccess = await _updateStatusToBackend('Diproses');
        if (isSuccess && mounted) {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.success,
            animType: AnimType.bottomSlide,
            dismissOnTouchOutside: false,
            dismissOnBackKeyPress: false,
            title: 'Berhasil',
            desc: 'Berhasil Konfirmasi Tugas!',
            btnOkText: 'SELESAI',
            btnOkColor: const Color(0xFF00B050),
            btnOkOnPress: () {
              setState(() {
                currentStatus = 'diproses';
              });
            },
          ).show();
        }
      },
    ).show();
  }

  void _showPendingTugas() {
    _catatanController.clear();
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Tunda Tugas',
      desc: 'Yakin ingin menunda (pending) Tugas ini?',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Konfirmasi',
      btnOkColor: const Color(0xFFD4A017),
      btnOkOnPress: () {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.info,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Column(
              children: [
                const Text(
                  "Berikan Catatan Penundaan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Contoh: Masih mengerjakan rute pokok...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          btnCancelText: 'Batalkan',
          btnCancelColor: Colors.grey,
          btnCancelOnPress: () {},
          btnOkText: 'Kirim',
          btnOkColor: const Color(0xFF00838F),
          btnOkOnPress: () async {
            bool isSuccess = await _updateStatusToBackend(
              'pending',
              catatan: _catatanController.text,
            );
            if (isSuccess && mounted) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.success,
                animType: AnimType.bottomSlide,
                dismissOnTouchOutside: false,
                dismissOnBackKeyPress: false,
                title: 'Berhasil',
                desc: 'Berhasil Memberikan Catatan Pending Tugas!',
                btnOkText: 'SELESAI',
                btnOkColor: const Color(0xFF00838F),
                btnOkOnPress: () {
                  setState(() {
                    currentStatus = 'pending';
                  });
                },
              ).show();
            }
          },
        ).show();
      },
    ).show();
  }

  void _showTolakTugas() {
    _catatanController.clear();
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: 'Tolak Tugas',
      desc: 'Yakin ingin menolak Tugas ini?',
      btnCancelText: 'Batalkan',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Konfirmasi',
      btnOkColor: const Color(0xFFD32F2F),
      btnOkOnPress: () {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.info,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Column(
              children: [
                const Text(
                  "Berikan Alasan Penolakan",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Contoh: Armada mengalami kerusakan...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          btnCancelText: 'Batalkan',
          btnCancelColor: Colors.grey,
          btnCancelOnPress: () {},
          btnOkText: 'Kirim',
          btnOkColor: const Color(0xFFD32F2F),
          btnOkOnPress: () async {
            bool isSuccess = await _updateStatusToBackend(
              'Ditolak',
              catatan: _catatanController.text,
            );

            if (isSuccess && mounted) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.success,
                animType: AnimType.bottomSlide,
                dismissOnTouchOutside: false,
                dismissOnBackKeyPress: false,
                title: 'Berhasil',
                desc: 'Anda Telah Menolak Tugas ini',
                btnOkText: 'SELESAI',
                btnOkColor: const Color(0xFF00838F),
                btnOkOnPress: () {
                  setState(() {
                    currentStatus = 'ditolak';
                  });
                },
              ).show();
            }
          },
        ).show();
      },
    ).show();
  }

  void _showTugasDitolakInfo() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.bottomSlide,
      title: 'Status Tugas',
      desc: 'Anda telah menolak penugasan ini.',
      btnOkText: 'Tutup',
      btnOkColor: const Color(0xFF00838F),
      btnOkOnPress: () {},
    ).show();
  }

  void _showTugasSelesaiInfo() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.infoReverse,
      animType: AnimType.bottomSlide,
      title: 'Tugas Selesai',
      desc:
          'Anda telah menyelesaikan tugas pengangkutan ini dan bukti telah terkirim.',
      btnOkText: 'Tutup',
      btnOkColor: const Color(0xFF2C8494),
      btnOkOnPress: () {},
    ).show();
  }

  Widget _buildFieldBox(
    String label,
    String value, {
    bool isMultiLine = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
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

  String _generateDaftarPetugasString() {
    List<dynamic> listPetugasRaw = tugasData['petugas'] ?? [];
    if (listPetugasRaw.isEmpty) {
      return "Belum ada petugas yang ditugaskan";
    }
    List<String> namaPetugasList = [];
    for (var p in listPetugasRaw) {
      var pObj = p['id_petugas'];
      String nama = 'Anonim';
      if (pObj is Map) {
        nama = pObj['nama_lengkap'] ?? 'Anonim';
      } else if (p['nama_lengkap'] != null) {
        nama = p['nama_lengkap'];
      }
      namaPetugasList.add(nama);
    }
    return namaPetugasList.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    String tglTugas = tugasData['tgl_pengangkutan'] ?? 'Belum Diatur';
    String waktuTugas = tugasData['waktu_pengangkutan'] ?? 'Belum Diatur';
    String daftarPetugas = _generateDaftarPetugasString();

    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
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
                      "Detail Tugas",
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldBox("Tanggal Penugasan", tglTugas),
                        _buildFieldBox("Waktu Penugasan", "Pukul $waktuTugas"),
                        _buildFieldBox(
                          "Daftar Petugas Dipilih",
                          daftarPetugas,
                          isMultiLine: true,
                        ),
                        const Text(
                          "Berkas Laporan",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: whiteColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/detail-berkas-laporan-petugas',
                                arguments: tugasData,
                              );
                            },
                            leading: Image.asset(
                              'assets/images/icon/personal-information.png',
                              width: 30,
                              height: 30,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.contact_page_outlined,
                                    color: darkColor,
                                    size: 30,
                                  ),
                            ),
                            title: const Text(
                              "Detail Isi Laporan",
                              style: TextStyle(
                                color: darkColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_circle_right_outlined,
                              color: cyanColor,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Divider(
                          color: whiteColor,
                          thickness: 2,
                          radius: BorderRadius.circular(15),
                        ),
                        const SizedBox(height: 10),
                        if (currentStatus == 'baru' ||
                            currentStatus == 'ditugaskan') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : _showKonfirmasiTugas,
                              icon: const Icon(
                                Icons.assignment_turned_in_outlined,
                                color: whiteColor,
                              ),
                              label: const Text(
                                "KONFIRMASI",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00B050),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _showPendingTugas,
                              icon: const Icon(
                                Icons.edit_square,
                                color: whiteColor,
                              ),
                              label: const Text(
                                "PENDING",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4A017),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _showTolakTugas,
                              icon: const Icon(
                                Icons.cancel_outlined,
                                color: whiteColor,
                              ),
                              label: const Text(
                                "TOLAK",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD32F2F),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ] else if (currentStatus == 'diproses') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/petugas-konfirmasi-tugas-selesai',
                                  arguments: tugasData,
                                );
                              },
                              icon: const Icon(
                                Icons.assignment_turned_in_outlined,
                                color: whiteColor,
                              ),
                              label: const Text(
                                "Selesaikan Tugas",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2C8494),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ] else if (currentStatus == 'selesai') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _showTugasSelesaiInfo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2C8494),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                "Tugas Telah Diselesaikan",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ] else if (currentStatus == 'pending') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : _showKonfirmasiTugas,
                              icon: const Icon(
                                Icons.assignment_turned_in_outlined,
                                color: whiteColor,
                              ),
                              label: const Text(
                                "KONFIRMASI",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00B050),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ] else if (currentStatus == 'ditolak') ...[
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _showTugasDitolakInfo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD32F2F),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                "Tugas Ditolak",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(color: cyanAccent),
              ),
            ),
        ],
      ),
    );
  }
}
