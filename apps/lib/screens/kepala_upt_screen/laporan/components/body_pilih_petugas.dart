import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyKUPTPilihPetugas extends StatefulWidget {
  const BodyKUPTPilihPetugas({super.key});

  @override
  State<BodyKUPTPilihPetugas> createState() => _BodyKUPTPilihPetugasState();
}

class _BodyKUPTPilihPetugasState extends State<BodyKUPTPilihPetugas> {
  bool isLoading = true;
  List<dynamic> listPetugas = [];
  Set<String> selectedPetugasIds = {};
  Map<String, dynamic> laporanData = {};
  bool isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        laporanData = args;
      }
      isInit = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchPetugasUpt();
  }

  Future<void> _fetchPetugasUpt() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');
      if (userId == null) {
        if (mounted) setState(() => isLoading = false);
        return;
      }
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
          if (mounted) setState(() => isLoading = false);
          return;
        }
        final urlPegawai = Uri.parse(
          '${ApiService.baseUrl}/superadmin/upt/${myUpt['_id']}/pegawai',
        );
        final resPegawai = await http.get(urlPegawai);
        if (resPegawai.statusCode == 200) {
          final data = jsonDecode(resPegawai.body);
          if (mounted) {
            setState(() {
              listPetugas = data['petugas'] ?? [];
              isLoading = false;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _toggleSelection(String idPetugas, String statusTugas) {
    if (statusTugas == 'bertugas') {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        title: 'Tidak Dapat Memilih',
        desc: 'Petugas ini sedang menjalankan tugas pengangkutan lainnya.',
        btnOkColor: Colors.orange,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    setState(() {
      if (selectedPetugasIds.contains(idPetugas)) {
        selectedPetugasIds.remove(idPetugas);
      } else {
        selectedPetugasIds.add(idPetugas);
      }
    });
  }

  void _lanjutKeAturJadwal() {
    Navigator.pushNamed(
      context,
      '/kupt-atur-jadwal-petugas',
      arguments: {
        'petugasIds': selectedPetugasIds.toList(),
        'laporanData': laporanData,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 15, right: 15),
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
                Text(
                  "Pilih Petugas",
                  style: text16WhiteBold.copyWith(fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: goldColor),
                const SizedBox(width: 10),
                const Text(
                  "Daftar Petugas Lapangan",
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
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: cyanAccent),
                  )
                : listPetugas.isEmpty
                ? const Center(
                    child: Text(
                      "Belum ada Petugas di UPT ini.",
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: listPetugas.length,
                    itemBuilder: (context, index) {
                      final petugas = listPetugas[index];
                      final id = petugas['_id'];
                      final nama = petugas['nama_lengkap'] ?? 'Tanpa Nama';
                      final noHp =
                          petugas['no_handphone'] ?? 'Belum Ditambahkan';
                      final status = petugas['status_tugas'] ?? 'senggang';
                      final bool isBertugas = status == 'bertugas';
                      final bool isSelected = selectedPetugasIds.contains(id);
                      Color cardBorderColor = whiteColor;
                      Color cardBgColor = Colors.transparent;
                      Color statusContainerColor = const Color(0xFFE0F7FA);
                      Color statusTextColor = const Color(0xFF0097A7);
                      String statusText = "Tersedia";
                      if (isBertugas) {
                        cardBorderColor = whiteColor;
                        cardBgColor = Colors.grey.withOpacity(0.5);
                        statusContainerColor = Colors.white;
                        statusTextColor = Colors.blue;
                        statusText = "Bertugas";
                      } else if (isSelected) {
                        cardBorderColor = const Color(0xFF00838F);
                        cardBgColor = const Color(0xFF00838F);
                      }
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: cardBgColor,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: cardBorderColor,
                            width: 1.5,
                          ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => _toggleSelection(id, status),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF00E676),
                                    ),
                                    child: Image.asset(
                                      'assets/images/icon/man.png',
                                      width: 35,
                                      height: 35,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nama,
                                          style: const TextStyle(
                                            color: cyanAccent,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          noHp,
                                          style: const TextStyle(
                                            color: whiteColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  isSelected
                                      ? Image.asset(
                                          'assets/images/icon/check.png',
                                          width: 30,
                                          height: 30,
                                        )
                                      : Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusContainerColor,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            statusText,
                                            style: TextStyle(
                                              color: statusTextColor,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (selectedPetugasIds.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: const BoxDecoration(
                color: Color(0xFF00838F),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "${selectedPetugasIds.length} Petugas Dipilih",
                    style: const TextStyle(
                      color: whiteColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _lanjutKeAturJadwal,
                      icon: const Icon(
                        Icons.assignment_add,
                        color: Color(0xFF00838F),
                      ),
                      label: const Text(
                        "Atur Jadwal Pemberangkatan",
                        style: TextStyle(
                          color: Color(0xFF00838F),
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: whiteColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
