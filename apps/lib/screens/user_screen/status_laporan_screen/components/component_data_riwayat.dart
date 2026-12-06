import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/components/text_format.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/screens/user_screen/status_laporan_screen/detail_riwayat_laporan.dart';

class ComponentDataRiwayatLaporan extends StatefulWidget {
  const ComponentDataRiwayatLaporan({super.key});

  @override
  State<ComponentDataRiwayatLaporan> createState() =>
      _ComponentDataRiwayatLaporanState();
}

class _ComponentDataRiwayatLaporanState
    extends State<ComponentDataRiwayatLaporan> {
  List<Map<String, dynamic>> riwayatLaporan = [];
  List<Map<String, dynamic>> filteredLaporan = [];
  bool isLoading = true;

  String _searchKeyword = '';
  String _selectedFilter = 'Data Terbaru';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    fetchRiwayatLaporan(isSilent: false);
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      fetchRiwayatLaporan(isSilent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchRiwayatLaporan({bool isSilent = false}) async {
    if (!isSilent) setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId == null) return;

      final url = Uri.parse('${ApiService.baseUrl}/laporan/user/$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        List<Map<String, dynamic>> parsedData = data.map((item) {
          DateTime dt = DateTime.parse(item['tanggal_dibuat']).toLocal();

          return {
            "_id": item['_id'],
            "id_laporan":
                "LP${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}-${item['_id'].toString().substring(18).toUpperCase()}",
            "hari": _getNamaHari(dt.weekday),
            "tanggal": "${dt.day} ${_getNamaBulan(dt.month)} ${dt.year}",
            "judul": item['judul'],
            "lokasi": item['lokasi_detail'],
            "status_string": item['status'] ?? 'Menunggu',
            "waktu_status":
                "${dt.day} ${_getNamaBulan(dt.month)} ${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}",
            "jumlah_foto": item['foto'] != null ? item['foto'].length : 0,
            "jumlah_video": item['video'] != null ? item['video'].length : 0,
            "raw_data": item,
          };
        }).toList();

        if (mounted) {
          setState(() {
            riwayatLaporan = parsedData;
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
    List<Map<String, dynamic>> results = List.from(riwayatLaporan);

    if (_searchKeyword.isNotEmpty) {
      results = results.where((laporan) {
        final judul = laporan['judul'].toString().toLowerCase();
        return judul.contains(_searchKeyword.toLowerCase());
      }).toList();
    }

    if (_selectedFilter == 'Data Terbaru') {
      results.sort((a, b) {
        DateTime dateA = DateTime.parse(a['raw_data']['tanggal_dibuat']);
        DateTime dateB = DateTime.parse(b['raw_data']['tanggal_dibuat']);
        return dateB.compareTo(dateA);
      });
    } else if (_selectedFilter == 'Data Terlama') {
      results.sort((a, b) {
        DateTime dateA = DateTime.parse(a['raw_data']['tanggal_dibuat']);
        DateTime dateB = DateTime.parse(b['raw_data']['tanggal_dibuat']);
        return dateA.compareTo(dateB);
      });
    } else if (_selectedFilter == 'Sesuai Nama') {
      results.sort(
        (a, b) => a['judul'].toString().toLowerCase().compareTo(
          b['judul'].toString().toLowerCase(),
        ),
      );
    }

    setState(() {
      filteredLaporan = results;
    });
  }

  String _getNamaHari(int weekday) {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return hari[weekday - 1];
  }

  String _getNamaBulan(int month) {
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return bulan[month - 1];
  }

  Map<String, dynamic> _getStatusConfig(String status) {
    String s = status.toLowerCase();

    if (s == 'menunggu') {
      return {
        "iconPath": 'assets/images/icon/stopwatch.png',
        "color": const Color(0xFFF39C12),
        "label": "Menunggu",
      };
    } else if (s == 'tervalidasi' || s == 'ditugaskan') {
      return {
        "iconPath": 'assets/images/icon/checklist.png',
        "color": const Color(0xFF2980B9),
        "label": "Tervalidasi",
      };
    } else if (s == 'diproses' || s == 'pending') {
      return {
        "iconPath": 'assets/images/icon/analysist.png',
        "color": const Color(0xFF2E8EAA),
        "label": "Ditangani",
      };
    } else if (s == 'selesai') {
      return {
        "iconPath": 'assets/images/icon/check.png',
        "color": const Color(0xFF108D2E),
        "label": "Selesai",
      };
    } else if (s == 'ditolak') {
      return {
        "iconPath": 'assets/images/icon/remove.png',
        "color": const Color(0xFFE5272A),
        "label": "Ditolak",
      };
    } else {
      return {
        "iconPath": 'assets/images/icon/information.png',
        "color": Colors.grey,
        "label": status.isNotEmpty ? status : "Tidak Diketahui",
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 20),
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
                        hintText: 'Cari Judul Laporan...',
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
                PopupMenuButton<String>(
                  color: silverColor,
                  borderRadius: BorderRadius.circular(20),
                  icon: const Icon(
                    Icons.library_books_rounded,
                    color: whiteColor,
                    size: 35,
                  ),
                  onSelected: (String result) {
                    setState(() {
                      _selectedFilter = result;
                      _applyFilter();
                    });
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'Data Terbaru',
                          child: Text(
                            'Data Terbaru',
                            style: TextStyle(
                              color: tealColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'Data Terlama',
                          child: Text(
                            'Data Terlama',
                            style: TextStyle(
                              color: tealColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'Sesuai Nama',
                          child: Text(
                            'Sesuai Nama (A-Z)',
                            style: TextStyle(
                              color: tealColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                ),
              ],
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: cyanColor),
                  )
                : RefreshIndicator(
                    color: cyanAccent,
                    backgroundColor: primaryColor,
                    onRefresh: () => fetchRiwayatLaporan(isSilent: false),
                    child: filteredLaporan.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.4,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.search_off_rounded,
                                        color: Colors.white54,
                                        size: 60,
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        "Tidak ada Data Laporan!",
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
                            padding: const EdgeInsets.only(bottom: 100),
                            itemCount: filteredLaporan.length,
                            itemBuilder: (context, index) {
                              var data = filteredLaporan[index];
                              var statusConfig = _getStatusConfig(
                                data['status_string'],
                              );
                              return Container(
                                margin: const EdgeInsets.only(bottom: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(15),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(15),
                                    onTap: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              DetailRiwayatLaporanUser(
                                                laporanData: data,
                                              ),
                                        ),
                                      );
                                      if (result == true) {
                                        fetchRiwayatLaporan(isSilent: false);
                                      }
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    Image.asset(
                                                      'assets/images/icon/credit-card.png',
                                                      height: 25,
                                                      errorBuilder: (c, e, s) =>
                                                          const Icon(
                                                            Icons.credit_card,
                                                            color: Colors.blue,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          const Text(
                                                            "# ID Laporan",
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                          Text(
                                                            data['id_laporan'],
                                                            style:
                                                                const TextStyle(
                                                                  color: Color(
                                                                    0xFF108D2E,
                                                                  ),
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  Image.asset(
                                                    'assets/images/icon/calendar.png',
                                                    height: 24,
                                                    errorBuilder: (c, e, s) =>
                                                        const Icon(
                                                          Icons.calendar_month,
                                                          color: Colors.black87,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        data['hari'],
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.black87,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      Text(
                                                        data['tanggal'],
                                                        style: const TextStyle(
                                                          fontSize: 10,
                                                          color:
                                                              Colors.blueAccent,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          child: Divider(
                                            color: Colors.grey.shade300,
                                            height: 1,
                                            thickness: 1,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: const Text(
                                                  "Judul Laporan",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: Text(
                                                  data['judul'],
                                                  style: const TextStyle(
                                                    color: Colors.black87,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  top: 8,
                                                  left: 8,
                                                ),
                                                child: const Text(
                                                  "Lokasi Sampah",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: Text(
                                                  data['lokasi'],
                                                  style: const TextStyle(
                                                    color: Colors.black87,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  top: 8,
                                                  left: 8,
                                                  bottom: 3,
                                                ),
                                                child: const Text(
                                                  "Status Laporan",
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                margin: const EdgeInsets.only(
                                                  left: 8,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Image.asset(
                                                      statusConfig['iconPath'],
                                                      height: 16,
                                                      width: 16,
                                                      errorBuilder: (c, e, s) =>
                                                          Icon(
                                                            Icons.info,
                                                            color:
                                                                statusConfig['color'],
                                                            size: 16,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Expanded(
                                                      child: RichText(
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        text: TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text:
                                                                  statusConfig['label'],
                                                              style: TextStyle(
                                                                color:
                                                                    statusConfig['color'],
                                                                fontSize: 11,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text:
                                                                  " - ${data['waktu_status']}",
                                                              style: const TextStyle(
                                                                color: Colors
                                                                    .black54,
                                                                fontSize: 10,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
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
                                            color: Colors.grey.shade300,
                                            height: 1,
                                            thickness: 1,
                                          ),
                                        ),
                                        Container(
                                          alignment: Alignment.center,
                                          padding: const EdgeInsets.all(10),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Image.asset(
                                                      'assets/images/icon/gallery.png',
                                                      height: 22,
                                                      errorBuilder: (c, e, s) =>
                                                          const Icon(
                                                            Icons.image,
                                                            color: Colors.blue,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 6,
                                                              vertical: 4,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: const Color(
                                                            0xFF0084D1,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                5,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          "${data['jumlah_foto']} Foto Dilampirkan",
                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Image.asset(
                                                      'assets/images/icon/album.png',
                                                      height: 22,
                                                      errorBuilder: (c, e, s) =>
                                                          const Icon(
                                                            Icons
                                                                .play_circle_fill,
                                                            color: Colors.green,
                                                          ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              horizontal: 6,
                                                              vertical: 4,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: const Color(
                                                            0xFF00B050,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                5,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          "${data['jumlah_video']} Video Dilampirkan",
                                                          style:
                                                              const TextStyle(
                                                                color: Colors
                                                                    .white,
                                                                fontSize: 9,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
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
