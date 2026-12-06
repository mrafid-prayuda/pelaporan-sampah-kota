import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/service/api_service.dart';

class BodyDaftarLaporanAdmin extends StatefulWidget {
  const BodyDaftarLaporanAdmin({super.key});

  @override
  State<BodyDaftarLaporanAdmin> createState() => _BodyDaftarLaporanAdminState();
}

class _BodyDaftarLaporanAdminState extends State<BodyDaftarLaporanAdmin> {
  List<Map<String, dynamic>> allLaporan = [];
  List<Map<String, dynamic>> filteredLaporan = [];
  bool isLoading = true;

  String _searchKeyword = '';
  String _selectedFilter = 'Semua';
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _fetchLaporanAdmin(isSilent: false);

    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchLaporanAdmin(isSilent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchLaporanAdmin({bool isSilent = false}) async {
    if (!isSilent) {
      setState(() => isLoading = true);
    }
    try {
      final url = Uri.parse('${ApiService.baseUrl}/laporan');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        List<Map<String, dynamic>> parsedData = data.map((item) {
          DateTime dt = DateTime.parse(item['tanggal_dibuat']).toLocal();

          var pengirim = item['user_id'] ?? {};
          String namaPengirim = pengirim is Map
              ? (pengirim['nama_lengkap'] ?? 'Anonim')
              : 'Anonim';
          String jkPengirim = pengirim is Map
              ? (pengirim['jenis_kelamin'] ?? 'Belum Diatur')
              : 'Belum Diatur';

          return {
            "_id": item['_id'],
            "id_laporan":
                "LP${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}${item['_id'].toString().substring(18).toUpperCase()}",
            "judul": item['judul'],
            "lokasi": item['lokasi_detail'],
            "status": item['status'] ?? 'Menunggu',
            "nama_pengirim": namaPengirim,
            "jk_pengirim": jkPengirim,
            "tanggal_lengkap":
                "${dt.day} ${_getNamaBulan(dt.month)} ${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}",
            "jumlah_foto": item['foto'] != null ? item['foto'].length : 0,
            "jumlah_video": item['video'] != null ? item['video'].length : 0,
            "raw_date": dt,
            "raw_data": item,
          };
        }).toList();

        if (mounted) {
          setState(() {
            allLaporan = parsedData;
            _applyFilter();
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      debugPrint("Error Fetch Admin Laporan: $e");
    }
  }

  void _applyFilter() {
    List<Map<String, dynamic>> results = List.from(allLaporan);

    if (_searchKeyword.isNotEmpty) {
      results = results.where((laporan) {
        return laporan['judul'].toString().toLowerCase().contains(
          _searchKeyword.toLowerCase(),
        );
      }).toList();
    }

    if (_selectedFilter != 'Semua') {
      results = results.where((laporan) {
        String dbStatus = laporan['status'].toString().toLowerCase();

        if (_selectedFilter == 'Tervalidasi') {
          return dbStatus == 'tervalidasi' || dbStatus == 'ditugaskan';
        } else if (_selectedFilter == 'Menunggu') {
          return dbStatus == 'menunggu';
        }

        return dbStatus == _selectedFilter.toLowerCase();
      }).toList();
    }

    results.sort((a, b) {
      DateTime dateA = a['raw_date'];
      DateTime dateB = b['raw_date'];
      return dateB.compareTo(dateA);
    });

    setState(() {
      filteredLaporan = results;
    });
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
        "iconPath": 'assets/images/icon/timer.png',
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
        "label": status,
      };
    }
  }

  Widget _buildAnimatedFilterBtn(String title) {
    bool isActive = _selectedFilter == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedFilter = title);
          _applyFilter();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: isActive ? 45 : 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? tealColor : Colors.grey.shade600,
            borderRadius: BorderRadius.circular(10),
            border: isActive ? Border.all(color: whiteColor, width: 2) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isActive && title == 'Semua')
                const Icon(
                  Icons.assignment_rounded,
                  color: whiteColor,
                  size: 16,
                ),
              if (isActive && title == 'Semua') const SizedBox(width: 5),
              Text(
                title,
                style: TextStyle(
                  color: whiteColor,
                  fontWeight: isActive ? FontWeight.w900 : FontWeight.bold,
                  fontSize: isActive ? 14 : 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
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
                  "Daftar Laporan Masuk",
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

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildAnimatedFilterBtn("Semua"),
                _buildAnimatedFilterBtn("Tervalidasi"),
                _buildAnimatedFilterBtn("Menunggu"),
              ],
            ),
          ),
          const SizedBox(height: 15),

          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: cyanColor),
                  )
                : RefreshIndicator(
                    color: cyanAccent,
                    backgroundColor: primaryColor,
                    onRefresh: () => _fetchLaporanAdmin(isSilent: false),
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
                                        "Tidak Ada Data Laporan",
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
                            itemCount: filteredLaporan.length,
                            itemBuilder: (context, index) {
                              var data = filteredLaporan[index];
                              var statusConf = _getStatusConfig(data['status']);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () async {
                                    final result = await Navigator.pushNamed(
                                      context,
                                      '/detail-laporan-admin',
                                      arguments: data,
                                    );
                                    if (result == true) {
                                      _fetchLaporanAdmin(isSilent: false);
                                    }
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  Image.asset(
                                                    'assets/images/icon/credit-card.png',
                                                    height: 30,
                                                    errorBuilder: (c, e, s) =>
                                                        const Icon(
                                                          Icons.credit_card,
                                                          color: Colors.blue,
                                                        ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          "# ID Laporan",
                                                          style: TextStyle(
                                                            color: Colors
                                                                .grey
                                                                .shade600,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        Text(
                                                          data['id_laporan'],
                                                          style:
                                                              const TextStyle(
                                                                color:
                                                                    greenColor,
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Image.asset(
                                                    statusConf['iconPath'],
                                                    height: 24,
                                                    errorBuilder: (c, e, s) =>
                                                        Icon(
                                                          Icons.info,
                                                          color:
                                                              statusConf['color'],
                                                        ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Flexible(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          "Status",
                                                          style: TextStyle(
                                                            color: Colors
                                                                .grey
                                                                .shade600,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        Text(
                                                          statusConf['label'],
                                                          style:
                                                              const TextStyle(
                                                                color:
                                                                    darkColor,
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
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
                                      Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Divider(
                                          height: 1,
                                          thickness: 2,
                                          color: Color(0xFFEEEEEE),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Judul Laporan",
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              data['judul'],
                                              style: const TextStyle(
                                                color: darkColor,
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(height: 8),
                                            Text(
                                              "Detail Lokasi",
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              data['lokasi'],
                                              style: const TextStyle(
                                                color: darkColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              "Nama Pengirim",
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Text(
                                                  data['nama_pengirim'],
                                                  style: const TextStyle(
                                                    color: darkColor,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (data['jk_pengirim'] !=
                                                    'Belum Diatur')
                                                  Text(
                                                    "  •  ${data['jk_pengirim']}",
                                                    style: TextStyle(
                                                      color:
                                                          Colors.grey.shade600,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              "Tanggal Laporan Terkirim",
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              data['tanggal_lengkap'],
                                              style: const TextStyle(
                                                color: cyanColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Divider(
                                          height: 1,
                                          thickness: 2,
                                          color: Colors.grey.shade400,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 12,
                                          right: 12,
                                          bottom: 12,
                                          top: 10,
                                        ),
                                        child: Row(
                                          children: [
                                            Image.asset(
                                              'assets/images/icon/album.png',
                                              height: 22,
                                              errorBuilder: (c, e, s) =>
                                                  const Icon(
                                                    Icons.image,
                                                    color: Colors.blue,
                                                  ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFF0084D1,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: Text(
                                                  "${data['jumlah_foto']} Foto Dilampirkan",
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Image.asset(
                                              'assets/images/icon/gallery.png',
                                              height: 22,
                                              errorBuilder: (c, e, s) =>
                                                  const Icon(
                                                    Icons.play_circle_fill,
                                                    color: Colors.green,
                                                  ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFF00B050,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(5),
                                                ),
                                                child: Text(
                                                  "${data['jumlah_video']} Video Dilampirkan",
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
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
