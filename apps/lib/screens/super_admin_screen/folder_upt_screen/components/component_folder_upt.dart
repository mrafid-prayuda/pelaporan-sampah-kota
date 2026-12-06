import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/setup_upt_screen.dart';

class ComponentFolderUpt extends StatefulWidget {
  const ComponentFolderUpt({super.key});

  @override
  State<ComponentFolderUpt> createState() => _ComponentFolderUptState();
}

class _ComponentFolderUptState extends State<ComponentFolderUpt> {
  List<dynamic> listUpt = [];
  List<dynamic> filteredUpt = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDataUpt();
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
    setState(() {
      filteredUpt = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.cyanAccent),
      );
    }

    if (listUpt.isEmpty) {
      return _buildEmptyState();
    }

    return _buildDataState();
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Belum ada Daftar UPT\nyang ditambahkan",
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
            onPressed: () =>
                Navigator.pushNamed(context, SetupUptScreen.routeName),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00838F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              "Tambahkan UPT",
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
    );
  }

  Widget _buildDataState() {
    return Column(
      children: [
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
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
          child: Stack(
            children: [
              RefreshIndicator(
                color: Colors.cyanAccent,
                backgroundColor: primaryColor,
                onRefresh: fetchDataUpt,
                child: filteredUpt.isEmpty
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
                                    "Folder UPT Tidak Ditemukan!",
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
                          top: 5,
                          bottom: 120,
                        ),
                        itemCount: filteredUpt.length,
                        itemBuilder: (context, index) {
                          final upt = filteredUpt[index];
                          return _buildUptCard(upt);
                        },
                      ),
              ),
              Positioned(
                right: 15,
                bottom: 110,
                child: InkWell(
                  onTap: () =>
                      Navigator.pushNamed(context, SetupUptScreen.routeName),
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
          ),
        ),
      ],
    );
  }
//
  Widget _buildUptCard(dynamic upt) {
    String namaUpt = upt['nama_upt'] ?? 'Nama UPT';
    String kepalaUpt = upt['kepala_upt_id'] != null
        ? upt['kepala_upt_id']['nama_lengkap']
        : 'Belum Ada';
    String alamatUpt = upt['alamat_upt'] ?? 'Alamat tidak diketahui';
    int jumlahPetugas = upt['jumlah_petugas'] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: whiteColor, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            Navigator.pushNamed(context, '/data-pegawai-diupt', arguments: upt);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(left: 5, right: 10),
                      child: Text(
                        namaUpt,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.visible,
                        style: text16WhiteBold.copyWith(fontSize: 18),
                      ),
                    ),
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Colors.cyanAccent,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(width: 5),
                    Text(
                      "Kepala UPT : ",
                      style: text12WhiteBold.copyWith(color: Colors.white70),
                    ),
                    Text(
                      kepalaUpt,
                      style: text12WhiteBold.copyWith(color: Colors.cyanAccent),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Divider(
                  color: whiteColor,
                  thickness: 2,
                  radius: BorderRadius.circular(15),
                ),
                const SizedBox(height: 5),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/images/icon/pin.png',
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(alamatUpt, style: text12WhiteBold)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Image.asset(
                      'assets/images/icon/sim.png',
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "$jumlahPetugas",
                      style: text12WhiteBold.copyWith(color: Colors.cyanAccent),
                    ),
                    const Text(" Petugas Kebersihan", style: text12WhiteBold),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
