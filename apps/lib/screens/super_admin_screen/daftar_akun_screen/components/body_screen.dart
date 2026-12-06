import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/screens/super_admin_screen/dashboard_super_admin.dart';

class BodyDaftarAkunPegawai extends StatefulWidget {
  const BodyDaftarAkunPegawai({super.key});

  @override
  State<BodyDaftarAkunPegawai> createState() => _BodyDaftarAkunPegawaiState();
}

class _BodyDaftarAkunPegawaiState extends State<BodyDaftarAkunPegawai> {
  List<dynamic> listAkun = [];
  List<dynamic> filteredAkun = [];
  bool isLoading = true;

  String _searchKeyword = '';
  String _selectedFilter = 'Berdasarkan Jabatan';

  final Color adminLightColor = const Color(0xFFFFF8E1);
  final Color adminDarkColor = const Color(0xFFFFB300);
  final Color kepalaUPTLightColor = const Color(0xFFE1F5FE);
  final Color kepalaUPTDarkColor = const Color(0xFF0288D1);
  final Color petugasLightColor = const Color(0xFFE0F7FA);
  final Color petugasDarkColor = const Color(0xFF0097A7);

  @override
  void initState() {
    super.initState();
    fetchDataAkun();
  }

  Future<void> fetchDataAkun() async {
    setState(() {
      isLoading = true;
    });

    try {
      final url = Uri.parse('${ApiService.baseUrl}/superadmin/akun');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        List<dynamic> fetchedData = jsonDecode(response.body);
        setState(() {
          listAkun = fetchedData;
          _applyFilter();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  int _getRolePriority(String role) {
    if (role == 'admin') return 1;
    if (role == 'kepala_upt') return 2;
    if (role == 'petugas') return 3;
    return 4;
  }

  void _applyFilter() {
    List<dynamic> results = listAkun;

    if (_searchKeyword.isNotEmpty) {
      results = results.where((user) {
        final name = (user['nama_lengkap'] ?? '').toString().toLowerCase();
        return name.contains(_searchKeyword.toLowerCase());
      }).toList();
    }

    if (_selectedFilter == 'Berdasarkan Jabatan') {
      results.sort((a, b) {
        int roleA = _getRolePriority(a['role']);
        int roleB = _getRolePriority(b['role']);
        return roleA.compareTo(roleB);
      });
    } else if (_selectedFilter == 'Berdasarkan Nama') {
      results.sort(
        (a, b) => (a['nama_lengkap'] ?? '').toString().compareTo(
          b['nama_lengkap'] ?? '',
        ),
      );
    } else if (_selectedFilter == 'Data Terbaru') {
      results.sort(
        (a, b) =>
            (b['createdAt'] ?? '').toString().compareTo(a['createdAt'] ?? ''),
      );
    } else if (_selectedFilter == 'Data Terlama') {
      results.sort(
        (a, b) =>
            (a['createdAt'] ?? '').toString().compareTo(b['createdAt'] ?? ''),
      );
    }

    setState(() {
      filteredAkun = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const SizedBox(height: 30),
          Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            child: const HeadersApp(),
          ),
          const SizedBox(height: 20),
          if (isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: Colors.cyanAccent),
              ),
            )
          else if (listAkun.isEmpty)
            _buildEmptyState()
          else
            _buildDataState(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Belum ada Akun\nyang ditambahkan",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: whiteColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 45,
              width: 200,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const DashboardSuperAdminScreen(initialIndex: 1),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                      transitionDuration: const Duration(milliseconds: 500),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00838F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Tambahkan Akun",
                  style: TextStyle(
                    fontSize: 14,
                    color: whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildDataState() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: goldColor),
                const SizedBox(width: 10),
                const Text(
                  "Daftar Akun",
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
                        hintText: 'Cari Nama Akun...',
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
                  borderRadius: BorderRadius.circular(50),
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
                          value: 'Berdasarkan Jabatan',
                          child: Text(
                            'Berdasarkan Jabatan',
                            style: TextStyle(
                              color: tealColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'Berdasarkan Nama',
                          child: Text(
                            'Berdasarkan Nama',
                            style: TextStyle(
                              color: tealColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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
                      ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: RefreshIndicator(
              color: cyanAccent,
              backgroundColor: primaryColor,
              onRefresh: fetchDataAkun,
              child: filteredAkun.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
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
                                  "Nama Akun Tidak Ditemukan!",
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
                        left: 10,
                        right: 10,
                        top: 5,
                        bottom: 120,
                      ),
                      itemCount: filteredAkun.length,
                      itemBuilder: (context, index) {
                        final user = filteredAkun[index];
                        return _buildUserCard(user);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(dynamic user) {
    String nama = user['nama_lengkap'] ?? 'Tanpa Nama';
    String email = user['email'] ?? 'Tanpa Email';
    String roleRaw = user['role'] ?? 'viewer';
    String jabatanDisplay = user['jabatan'] ?? 'Unknown';

    Color borderAvatar;
    Color borderBox;
    Color bgBox;

    if (roleRaw == 'admin') {
      borderAvatar = adminLightColor;
      borderBox = adminDarkColor;
      bgBox = adminLightColor;
    } else if (roleRaw == 'kepala_upt') {
      borderAvatar = kepalaUPTLightColor;
      borderBox = kepalaUPTDarkColor;
      bgBox = kepalaUPTLightColor;
    } else {
      borderAvatar = petugasLightColor;
      borderBox = petugasDarkColor;
      bgBox = petugasLightColor;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: whiteColor, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          onTap: () async {
            final result = await Navigator.pushNamed(
              context,
              '/detail-akun-pegawai',
              arguments: user,
            );

            if (result == true) {
              fetchDataAkun();
            }
          },
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 1,
          ),
          leading: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: borderAvatar,
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/icon/man.png',
              width: 30,
              height: 30,
            ),
          ),
          title: Text(
            nama,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              email,
              style: const TextStyle(
                color: silverColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: bgBox,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderBox, width: 1.5),
            ),
            child: Text(
              jabatanDisplay,
              style: TextStyle(
                color: borderBox,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
