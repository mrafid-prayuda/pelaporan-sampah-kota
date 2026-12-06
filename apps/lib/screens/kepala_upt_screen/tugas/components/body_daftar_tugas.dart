import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/service/api_service.dart';

class BodyDaftarTugasKUPT extends StatefulWidget {
  const BodyDaftarTugasKUPT({super.key});

  @override
  State<BodyDaftarTugasKUPT> createState() => _BodyDaftarTugasKUPTState();
}

class _BodyDaftarTugasKUPTState extends State<BodyDaftarTugasKUPT> {
  bool isLoading = true;
  bool hasUpt = false;
  String? myUptId;

  List<Map<String, dynamic>> allTugas = [];
  List<Map<String, dynamic>> filteredTugas = [];
  String _searchKeyword = '';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _initFetch();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _initFetch() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      if (userId == null) return;

      final urlUpt = Uri.parse('${ApiService.baseUrl}/superadmin/upt');
      final resUpt = await http.get(urlUpt);

      if (resUpt.statusCode == 200) {
        List<dynamic> allUpt = jsonDecode(resUpt.body);
        for (var u in allUpt) {
          if (u['kepala_upt_id'] != null &&
              u['kepala_upt_id']['_id'] == userId) {
            myUptId = u['_id'];
            hasUpt = true;
            break;
          }
        }
      }

      if (hasUpt && myUptId != null) {
        await _fetchTugasKUPT(isSilent: false);
        _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
          _fetchTugasKUPT(isSilent: true);
        });
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _fetchTugasKUPT({bool isSilent = false}) async {
    if (!isSilent) setState(() => isLoading = true);
    try {
      final url = Uri.parse('${ApiService.baseUrl}/laporan/upt/$myUptId');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // FILTER: HANYA AMBIL LAPORAN YANG SUDAH ADA PETUGASNYA
        var tugasData = data.where((item) {
          var petugas = item['petugas'] as List?;
          return petugas != null && petugas.isNotEmpty;
        }).toList();

        List<Map<String, dynamic>> parsedData = tugasData.map((item) {
          return {
            "_id": item['_id'],
            "judul": item['judul'] ?? '-',
            "lokasi": item['lokasi_detail'] ?? '-',
            "status": item['status'] ?? 'Menunggu',
            "jumlah_petugas": (item['petugas'] as List?)?.length ?? 0,
            "tgl_pengangkutan": item['tgl_pengangkutan'] ?? '-',
            "waktu_pengangkutan": item['waktu_pengangkutan'] ?? '-',
            "raw_data": item,
          };
        }).toList();

        if (mounted) {
          setState(() {
            allTugas = parsedData;
            _applyFilter();
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _applyFilter() {
    List<Map<String, dynamic>> results = List.from(allTugas);
    if (_searchKeyword.isNotEmpty) {
      results = results.where((tugas) {
        return tugas['judul'].toString().toLowerCase().contains(
          _searchKeyword.toLowerCase(),
        );
      }).toList();
    }
    setState(() => filteredTugas = results);
  }

  // ===============================================
  // LOGIKA MAPPING ICON DAN LABEL STATUS (FULL TEXT)
  // ===============================================
  Map<String, dynamic> _getTaskStatusConfig(String status) {
    String s = status.toLowerCase();

    if (s == 'menunggu') {
      return {
        "iconPath": 'assets/images/icon/stopwatch.png',
        "label": "Menunggu Validasi",
        "dotColor": Colors.orange,
      };
    } else if (s == 'tervalidasi' || s == 'ditugaskan') {
      return {
        "iconPath": 'assets/images/icon/checklist.png',
        "label": "Laporan Tervalidasi",
        "dotColor": Colors.blue,
      };
    } else if (s == 'diproses' || s == 'pending') {
      return {
        "iconPath": 'assets/images/icon/timer.png',
        "label": "Sedang Ditangani Petugas",
        "dotColor": const Color(0xFFE4A11B), // Kuning Emas
      };
    } else if (s == 'selesai') {
      return {
        "iconPath": 'assets/images/icon/check.png',
        "label": "Telah Ditangani",
        "dotColor": const Color(0xFF00B050), // Hijau
      };
    } else if (s == 'ditolak') {
      return {
        "iconPath": 'assets/images/icon/remove.png',
        "label": "Laporan Ditolak",
        "dotColor": const Color(0xFFD32F2F), // Merah
      };
    } else {
      return {
        "iconPath": 'assets/images/icon/information.png',
        "label": status,
        "dotColor": Colors.grey,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && allTugas.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: cyanAccent));
    }
    if (!hasUpt) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Belum ada UPT",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: whiteColor,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Anda belum di Tambahkan ke UPT",
              style: text14WhiteBold.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 100),
          ],
        ),
      );
    }
    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 15),
            child: const HeadersApp(),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: goldColor),
                const SizedBox(width: 10),
                const Text(
                  "Daftar Tugas Berlangsung",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: whiteColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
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
                      onChanged: (value) {
                        _searchKeyword = value;
                        _applyFilter();
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari Nama Laporan...',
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
          const SizedBox(height: 25),
          Expanded(
            child: RefreshIndicator(
              color: cyanAccent,
              backgroundColor: primaryColor,
              onRefresh: () => _fetchTugasKUPT(isSilent: false),
              child: filteredTugas.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Belum ada Daftar Tugas",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: whiteColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "Daftar Tugas akan tampil Ketika\nAnda memberi perintah Tugas pengangkutan",
                                  textAlign: TextAlign.center,
                                  style: text14WhiteBold.copyWith(
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(
                        left: 15,
                        right: 15,
                        bottom: 100,
                      ),
                      itemCount: filteredTugas.length,
                      itemBuilder: (context, index) {
                        var data = filteredTugas[index];
                        var statusConf = _getTaskStatusConfig(data['status']);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () async {
                              await Navigator.pushNamed(
                                context,
                                '/kupt-detail-penugasan',
                                arguments: data['raw_data'],
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        statusConf['iconPath'],
                                        height: 20,
                                        errorBuilder: (c, e, s) => const Icon(
                                          Icons.info,
                                          color: Colors.grey,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // ---> BUNGKUS DENGAN EXPANDED AGAR AMAN OVERFLOW <---
                                      Expanded(
                                        child: Text(
                                          statusConf['label'],
                                          style: const TextStyle(
                                            color: darkColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w900,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: statusConf['dotColor'],
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    thickness: 1.5,
                                    radius: BorderRadius.circular(15),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 20,
                                    right: 15,
                                    top: 15,
                                    bottom: 15,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Judul Laporan",
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        data['judul'],
                                        style: const TextStyle(
                                          color: darkColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Detail Lokasi",
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        data['lokasi'],
                                        style: const TextStyle(
                                          color: darkColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Jumlah Petugas",
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            "${data['jumlah_petugas']} Petugas",
                                            style: const TextStyle(
                                              color: darkColor,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          // ---> BUNGKUS EXPANDED UNTUK SUB-STATUS PANJANG <---
                                          Expanded(
                                            child: Text(
                                              "  •  ${statusConf['label']}",
                                              style: TextStyle(
                                                color: Colors.grey.shade500,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Tanggal Penugasan",
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        data['tgl_pengangkutan'],
                                        style: const TextStyle(
                                          color: cyanColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Waktu Penugasan",
                                        style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      data['waktu_pengangkutan'] != '-'
                                          ? RichText(
                                              text: TextSpan(
                                                children: [
                                                  const TextSpan(
                                                    text: "Pukul ",
                                                    style: TextStyle(
                                                      color: darkColor,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text:
                                                        data['waktu_pengangkutan'],
                                                    style: const TextStyle(
                                                      color: cyanColor,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : const Text(
                                              "-",
                                              style: TextStyle(
                                                color: cyanColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
