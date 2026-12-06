import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class AdminBodyPegawaiUPT extends StatefulWidget {
  const AdminBodyPegawaiUPT({super.key});

  @override
  State<AdminBodyPegawaiUPT> createState() => _AdminBodyPegawaiUPTState();
}

class _AdminBodyPegawaiUPTState extends State<AdminBodyPegawaiUPT> {
  Map<String, dynamic> uptData = {};
  Map<String, dynamic>? kepalaUpt;
  List<dynamic> listPetugas = [];
  List<dynamic> filteredPetugas = [];
  bool isLoading = true;
  bool isInit = false;

  final Color kepalaUPTLightColor = const Color(0xFFE1F5FE);
  final Color kepalaUPTDarkColor = const Color(0xFF0288D1);
  final Color petugasLightColor = const Color(0xFFE0F7FA);
  final Color petugasDarkColor = const Color(0xFF0097A7);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        uptData = args as Map<String, dynamic>;
        fetchDataPegawai();
      }
      isInit = true;
    }
  }

  // ==========================================
  // TARIK DATA DARI API (SAMA SEPERTI SUPER ADMIN)
  // ==========================================
  Future<void> fetchDataPegawai() async {
    setState(() => isLoading = true);
    try {
      final url = Uri.parse(
        '${ApiService.baseUrl}/superadmin/upt/${uptData['_id']}/pegawai',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          kepalaUpt = data['kepala_upt'];
          listPetugas = data['petugas'];
          filteredPetugas = listPetugas;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  // ==========================================
  // FILTER PENCARIAN BERDASARKAN NAMA / NO HP
  // ==========================================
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
    setState(() {
      filteredPetugas = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            margin: const EdgeInsets.only(left: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_circle_left_outlined,
                    color: whiteColor,
                    size: 32,
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(top: 6, left: 15, right: 10),
                    child: Text(
                      '${uptData['nama_upt'] ?? 'UPT'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text16WhiteBold,
                    ),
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
                const SizedBox(width: 10),
                Container(width: 4, height: 18, color: goldColor),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Daftar Pegawai UPT",
                    style: text14WhiteBold,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ==========================================
          // SEARCH BAR KHUSUS NO HP & NAMA
          // ==========================================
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
                      border: Border.all(color: whiteColor, width: 2),
                    ),
                    child: TextField(
                      style: text14WhiteBold,
                      cursorColor: whiteColor,
                      onChanged: (value) => _runFilter(value),
                      decoration: InputDecoration(
                        hintText: 'Cari Nama ...',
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
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(color: Colors.cyanAccent),
            )
          else if (kepalaUpt != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: _buildPegawaiCard(
                kepalaUpt!,
                kepalaUPTLightColor,
                kepalaUPTDarkColor,
                'Kepala UPT',
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(
              color: whiteColor,
              thickness: 2,
              radius: BorderRadius.circular(20),
            ),
          ),
          Expanded(
            child: isLoading
                ? const SizedBox()
                : filteredPetugas.isEmpty
                ? _buildEmptyState()
                : _buildListPetugas(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.people_alt_outlined, color: Colors.white54, size: 60),
        SizedBox(height: 15),
        Text(
          "Belum ada Daftar Petugas\nyang ditugaskan di UPT ini",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white54,
            height: 1.5,
          ),
        ),
        SizedBox(height: 100),
      ],
    );
  }

  // ==========================================
  // LISTVIEW TANPA TOMBOL FLOATING ACTION BUTTON (FAB)
  // ==========================================
  Widget _buildListPetugas() {
    return RefreshIndicator(
      color: Colors.cyanAccent,
      backgroundColor: primaryColor,
      onRefresh: fetchDataPegawai,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          left: 15,
          right: 15,
          top: 10,
          bottom: 100,
        ),
        itemCount: filteredPetugas.length,
        itemBuilder: (context, index) {
          final petugas = filteredPetugas[index];
          return _buildPegawaiCard(
            petugas,
            petugasLightColor,
            petugasDarkColor,
            'Petugas',
          );
        },
      ),
    );
  }

  // ==========================================
  // CARD PEGAWAI MENAMPILKAN NAMA & NO HP (TIDAK BISA DIKLIK)
  // ==========================================
  Widget _buildPegawaiCard(
    dynamic user,
    Color bgColor,
    Color textColor,
    String roleDisplay,
  ) {
    String nama = user['nama_lengkap'] ?? 'Tanpa Nama';
    String noHp =
        user['no_handphone'] ?? 'Belum Ditambahkan'; // <--- Tampilkan No HP

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: whiteColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          // FIX: onTap DIHAPUS. Mode Read-Only mutlak!
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 5,
          ),
          leading: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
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
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.tablet_mac_rounded,
                  color: whiteColor,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    noHp,
                    style: const TextStyle(
                      fontSize: 13,
                      color: whiteColor,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roleDisplay,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
