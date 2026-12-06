import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyPegawaiUpt extends StatefulWidget {
  const BodyPegawaiUpt({super.key});

  @override
  State<BodyPegawaiUpt> createState() => _BodyPegawaiUptState();
}

class _BodyPegawaiUptState extends State<BodyPegawaiUpt> {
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

  void _runFilter(String enteredKeyword) {
    List<dynamic> results = [];
    if (enteredKeyword.isEmpty) {
      results = listPetugas;
    } else {
      results = listPetugas.where((petugas) {
        final name = (petugas['nama_lengkap'] ?? '').toString().toLowerCase();
        final idPegawai = (petugas['id_pegawai'] ?? '')
            .toString()
            .toLowerCase();
        return name.contains(enteredKeyword.toLowerCase()) ||
            idPegawai.contains(enteredKeyword.toLowerCase());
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
                Container(
                  margin: const EdgeInsets.only(top: 6, left: 15),
                  child: Text(
                    '${uptData['nama_upt'] ?? 'UPT'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text16WhiteBold,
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
                Expanded(
                  child: const Text(
                    "Daftar Pegawai",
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
                        hintText: 'Cari Nama atau ID...',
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
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(color: whiteColor, thickness: 2),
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
      children: [
        const Text(
          "Belum ada Daftar\nPetugas yang ditambahkan",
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
          width: 220,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/tambah-data-petugas',
                arguments: uptData,
              ).then((value) {
                if (value == true) {
                  fetchDataPegawai();
                }
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00838F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              "Tambahkan Petugas",
              style: TextStyle(
                fontSize: 14,
                color: whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListPetugas() {
    return Stack(
      children: [
        RefreshIndicator(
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
        ),
        Positioned(
          right: 20,
          bottom: 30,
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                '/tambah-data-petugas',
                arguments: uptData,
              ).then((value) {
                if (value == true) {
                  fetchDataPegawai();
                }
              });
            },
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: whiteColor,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.add, color: primaryColor, size: 35),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPegawaiCard(
    dynamic user,
    Color bgColor,
    Color textColor,
    String roleDisplay,
  ) {
    String nama = user['nama_lengkap'] ?? 'Tanpa Nama';
    String idPegawai = user['id_pegawai'] ?? '-';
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
          onTap: () async {
            final result = await Navigator.pushNamed(
              context,
              '/detail-data-pegawai-upt',
              arguments: {
                'user': user,
                'nama_upt': uptData['nama_upt'] ?? 'UPT',
              },
            );
            if (result == true) {
              fetchDataPegawai();
            }
          },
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
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              idPegawai,
              style: const TextStyle(
                color: whiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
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
