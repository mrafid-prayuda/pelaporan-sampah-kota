import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/service/api_service.dart';

class BodyKUPTDetailPenugasan extends StatefulWidget {
  const BodyKUPTDetailPenugasan({super.key});

  @override
  State<BodyKUPTDetailPenugasan> createState() =>
      _BodyKUPTDetailPenugasanState();
}

class _BodyKUPTDetailPenugasanState extends State<BodyKUPTDetailPenugasan> {
  Map<String, dynamic> laporanData = {};
  bool isInit = false;
  Timer? _refreshTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        laporanData = args;
        _startAutoRefresh();
      }
      isInit = true;
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchDetailPenugasan(isSilent: true);
    });
  }

  Future<void> _fetchDetailPenugasan({bool isSilent = false}) async {
    final idLaporan = laporanData['_id'];
    if (idLaporan == null) return;

    try {
      final url = Uri.parse('${ApiService.baseUrl}/laporan/detail/$idLaporan');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final freshData = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            laporanData = freshData;
          });
        }
      }
    } catch (e) {
      // No Error
    }
  }

  Map<String, dynamic> _getPetugasStatusInfo(
    String localStatus,
    String localCatatan,
  ) {
    String status = localStatus.toLowerCase();

    if (status == 'diproses' || status == 'konfirmasi') {
      return {
        "label": "Konfirmasi",
        "color": const Color(0xFF108D2E),
        "catatan": "Petugas telah Konfirmasi Perintah Penugasan.",
      };
    } else if (status == 'selesai') {
      return {
        "label": "Selesai",
        "color": const Color(0xFF2980B9),
        "catatan": localCatatan.isNotEmpty
            ? localCatatan
            : "Petugas telah menyelesaikan Tugas Pengangkutan.",
      };
    } else if (status == 'pending') {
      return {
        "label": "Pending",
        "color": const Color(0xFFDEA200),
        "catatan": localCatatan.isNotEmpty
            ? localCatatan
            : "Petugas menunda penugasan.",
      };
    } else if (status == 'ditolak') {
      return {
        "label": "Ditolak",
        "color": const Color(0xFFE5272A),
        "catatan": localCatatan.isNotEmpty
            ? localCatatan
            : "Petugas menolak penugasan.",
      };
    } else {
      return {
        "label": "Menunggu",
        "color": const Color(0xFF454545),
        "catatan": "Petugas belum merespon Perintah Penugasan.",
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    String judulLaporan = laporanData['judul'] ?? 'Tidak ada Judul';
    List<dynamic> listPetugas = laporanData['petugas'] ?? [];

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                  "Detail Penugasan",
                  style: TextStyle(
                    color: whiteColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              judulLaporan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: whiteColor,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 25),
          Expanded(
            child: RefreshIndicator(
              color: cyanAccent,
              backgroundColor: primaryColor,
              onRefresh: () => _fetchDetailPenugasan(isSilent: false),
              child: listPetugas.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: const Center(
                            child: Text(
                              "Belum ada Petugas yang ditugaskan.",
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: listPetugas.length,
                      itemBuilder: (context, index) {
                        var petugasItem = listPetugas[index];
                        var userObj = petugasItem['id_petugas'];
                        String nama = 'Anonim';
                        String noHp = '-';
                        if (userObj is Map) {
                          nama = userObj['nama_lengkap'] ?? 'Anonim';
                          noHp = userObj['no_handphone'] ?? '-';
                        }
                        String statusIndividual =
                            petugasItem['status_tugas'] ?? 'Menunggu';
                        String catatanIndividual = petugasItem['catatan'] ?? '';

                        var statusInfo = _getPetugasStatusInfo(
                          statusIndividual,
                          catatanIndividual,
                        );
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: whiteColor, width: 2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nama,
                                          style: const TextStyle(
                                            color: cyanAccent,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          noHp,
                                          style: const TextStyle(
                                            color: whiteColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.only(right: 3),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusInfo['color'],
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        width: 1.5,
                                        color: whiteColor,
                                      ),
                                    ),
                                    child: Text(
                                      statusInfo['label'],
                                      style: const TextStyle(
                                        color: whiteColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Catatan:",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                statusInfo['catatan'],
                                style: const TextStyle(
                                  color: whiteColor,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/kupt-monitoring-progress-tugas',
                        arguments: laporanData,
                      );
                    },
                    icon: const Icon(
                      Icons.assignment_rounded,
                      color: whiteColor,
                      size: 25,
                    ),
                    label: const Text(
                      "Lihat Progress Tugas",
                      style: TextStyle(
                        color: whiteColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF108D2E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/kupt-tambah-petugas-penugasan',
                        arguments: laporanData,
                      );
                    },
                    icon: const Icon(
                      Icons.assignment_add,
                      color: whiteColor,
                      size: 25,
                    ),
                    label: const Text(
                      "Tambahkan Petugas",
                      style: TextStyle(
                        color: whiteColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C8494),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
