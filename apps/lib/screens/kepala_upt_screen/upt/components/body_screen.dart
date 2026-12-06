import 'dart:convert';
import 'package:apps/components/headers_app.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyUPTkepalaUPT extends StatefulWidget {
  const BodyUPTkepalaUPT({super.key});

  @override
  State<BodyUPTkepalaUPT> createState() => _BodyUPTkepalaUPTState();
}

class _BodyUPTkepalaUPTState extends State<BodyUPTkepalaUPT> {
  bool isLoading = true;
  bool hasUpt = false;

  Map<String, dynamic> uptData = {};
  Map<String, dynamic>? kepalaUpt;
  List<dynamic> listPetugas = [];
  List<dynamic> filteredPetugas = [];

  final Color kepalaUPTLightColor = const Color(0xFFE1F5FE);
  final Color kepalaUPTDarkColor = const Color(0xFF0288D1);
  final Color petugasLightColor = const Color(0xFFE0F7FA);
  final Color petugasDarkColor = const Color(0xFF0097A7);

  @override
  void initState() {
    super.initState();
    _fetchMyUptData();
  }

  Future<void> _fetchMyUptData() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      if (userId == null) return;
      final urlUpt = Uri.parse('${ApiService.baseUrl}/superadmin/upt');
      final resUpt = await http.get(urlUpt);
      if (resUpt.statusCode == 200) {
        List<dynamic> allUpt = jsonDecode(resUpt.body);
        Map<String, dynamic>? myUpt;
        for (var u in allUpt) {
          if (u['kepala_upt_id'] != null &&
              u['kepala_upt_id']['_id'] == userId) {
            myUpt = u;
            break;
          }
        }
        if (myUpt == null) {
          if (!mounted) return;
          setState(() {
            hasUpt = false;
            isLoading = false;
          });
          return;
        }
        final urlPegawai = Uri.parse(
          '${ApiService.baseUrl}/superadmin/upt/${myUpt['_id']}/pegawai',
        );
        final resPegawai = await http.get(urlPegawai);

        if (resPegawai.statusCode == 200) {
          final data = jsonDecode(resPegawai.body);
          if (!mounted) return;
          setState(() {
            hasUpt = true;
            uptData = data['upt'] ?? myUpt!;
            kepalaUpt = data['kepala_upt'];
            listPetugas = data['petugas'] ?? [];
            filteredPetugas = listPetugas;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching KUPT UPT: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _runFilter(String enteredKeyword) {
    List<dynamic> results = [];
    if (enteredKeyword.isEmpty) {
      results = listPetugas;
    } else {
      results = listPetugas.where((petugas) {
        final name = (petugas['nama_lengkap'] ?? '').toString().toLowerCase();
        final noHp = (petugas['no_handphone'] ?? '').toString().toLowerCase();
        return name.contains(enteredKeyword.toLowerCase()) ||
            noHp.contains(enteredKeyword.toLowerCase());
      }).toList();
    }
    setState(() => filteredPetugas = results);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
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
            margin: const EdgeInsets.symmetric(horizontal: 10),
            child: HeadersApp(),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: goldColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Daftar Pegawai ${uptData['nama_upt'] ?? 'UPT'}",
                    style: text14WhiteBold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
                        hintText: 'Cari Nama atau No HP...',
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
          const SizedBox(height: 20),
          Expanded(
            child: RefreshIndicator(
              color: cyanAccent,
              backgroundColor: primaryColor,
              onRefresh: _fetchMyUptData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.only(
                  left: 15,
                  right: 15,
                  bottom: 100,
                ),
                children: [
                  if (kepalaUpt != null)
                    _buildPegawaiCard(
                      kepalaUpt!,
                      kepalaUPTLightColor,
                      kepalaUPTDarkColor,
                      'Kepala UPT',
                    ),
                  Divider(
                    color: whiteColor,
                    thickness: 2,
                    radius: BorderRadius.circular(15),
                  ),
                  const SizedBox(height: 10),
                  if (filteredPetugas.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: Text(
                          "Tidak ada Petugas Lapangan.",
                          style: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filteredPetugas
                        .map(
                          (petugas) => _buildPegawaiCard(
                            petugas,
                            petugasLightColor,
                            petugasDarkColor,
                            'Petugas',
                          ),
                        )
                        .toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPegawaiCard(
    dynamic user,
    Color bgColor,
    Color textColor,
    String roleDisplay,
  ) {
    String nama = user['nama_lengkap'] ?? 'Tanpa Nama';
    String noHp = user['no_handphone'] ?? 'Belum Ditambahkan';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: whiteColor, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          onTap: () {
            Navigator.pushNamed(
              context,
              '/kupt-detail-pegawai-upt',
              arguments: {
                'user': user,
                'nama_upt': uptData['nama_upt'] ?? 'UPT',
              },
            );
          },
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 8,
          ),
          leading: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
            child: Image.asset(
              'assets/images/icon/man.png',
              width: 35,
              height: 35,
            ),
          ),
          title: Text(
            nama,
            style: const TextStyle(
              color: cyanAccent,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              noHp,
              style: const TextStyle(
                color: whiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roleDisplay,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
