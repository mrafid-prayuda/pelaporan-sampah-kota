import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
// WAJIB IMPORT INI BUAT LEMPAR KE TAB RIWAYAT
import 'package:apps/screens/user_screen/user_dashboard.dart';

class UserMenuDataLaporan extends StatefulWidget {
  const UserMenuDataLaporan({super.key});

  @override
  State<UserMenuDataLaporan> createState() => _UserMenuDataLaporanState();
}

class _UserMenuDataLaporanState extends State<UserMenuDataLaporan> {
  // Variabel Penampung Jumlah Data
  String countTotal = "0";
  String countDivalidasi = "0";
  String countDitolak = "0";
  String countDitangani = "0";

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLaporanStats();
  }

  // ==========================================
  // FUNGSI HITUNG STATISTIK LAPORAN
  // ==========================================
  Future<void> _fetchLaporanStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId');

      if (userId == null) return;

      final url = Uri.parse('${ApiService.baseUrl}/laporan/user/$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        int total = data.length;
        int divalidasi = 0;
        int ditolak = 0;
        int ditangani = 0;

        for (var item in data) {
          String status = item['status'] ?? '';

          // Laporan Valid (Tervalidasi, sedang Diproses, atau sudah Selesai)
          if (status == 'Tervalidasi' ||
              status == 'Diproses' ||
              status == 'Selesai') {
            divalidasi++;
          }
          // Laporan yang ditangani langsung oleh petugas
          if (status == 'Diproses') {
            ditangani++;
          }
          // Laporan ditolak admin
          if (status == 'Ditolak') {
            ditolak++;
          }
        }

        if (mounted) {
          setState(() {
            countTotal = total.toString();
            countDivalidasi = divalidasi.toString();
            countDitolak = ditolak.toString();
            countDitangani = ditangani.toString();
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching stats: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ==========================================
  // WIDGET CARD DENGAN NAVIGASI KE RIWAYAT
  // ==========================================
  Widget buildListCard(
    String count,
    String title,
    Color countColor,
    String iconPath,
  ) {
    return InkWell(
      onTap: () {
        // Meluncur langsung ke Tab Riwayat Laporan (Index 2)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const UserDashboardScreen(initialIndex: 2),
          ),
        );
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Image.asset(
              iconPath,
              height: 25,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.assignment, color: countColor, size: 25),
            ),
            const SizedBox(width: 10),
            // Loading text kalau data belum kelar ditarik
            isLoading
                ? SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      color: countColor,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    count,
                    style: text14PrimaryBold.copyWith(
                      color: countColor,
                      fontSize: 16,
                    ),
                  ),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: text13blackBold)),
            Container(
              width: 5,
              height: 25,
              decoration: BoxDecoration(
                color: tealColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons
                  .arrow_circle_right_rounded, // <-- Sesuai request icon cyanColor
              color: cyanColor,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              margin: const EdgeInsets.only(left: 5),
              width: 4,
              height: 18,
              color: goldenColor,
            ),
            Container(
              margin: const EdgeInsets.only(left: 8),
              child: const Text("Data Pelaporan Anda", style: text14WhiteBold),
            ),
          ],
        ),
        const SizedBox(height: 15),
        buildListCard(
          countTotal,
          "Laporan berhasil dibuat",
          Colors.blue,
          'assets/images/icon/report.png',
        ),
        buildListCard(
          countDivalidasi,
          "Laporan telah divalidasi",
          greenColor,
          'assets/images/icon/document.png',
        ),
        buildListCard(
          countDitolak,
          "Laporan gagal divalidasi",
          redColor,
          'assets/images/icon/delete.png',
        ),
        buildListCard(
          countDitangani,
          "Laporan sedang ditangani",
          tealColor,
          'assets/images/icon/analysist.png',
        ),
      ],
    );
  }
}
