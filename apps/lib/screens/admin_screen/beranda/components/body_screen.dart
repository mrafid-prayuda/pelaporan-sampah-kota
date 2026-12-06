import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/headers_app.dart' show HeadersApp;
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyAdminBerandaScreen extends StatefulWidget {
  const BodyAdminBerandaScreen({super.key});

  @override
  State<BodyAdminBerandaScreen> createState() => _BodyAdminBerandaScreenState();
}

class _BodyAdminBerandaScreenState extends State<BodyAdminBerandaScreen> {
  // Variabel Cuaca & Greeting
  String namaLengkap = "Memuat...";
  String temp = "--°C";
  String weatherDesc = "Memuat cuaca...";
  String weatherIcon = "04d";

  // Variabel Statistik
  bool isLoading = true;
  int totalMenunggu = 0;
  int totalTervalidasi = 0;
  int totalDiproses = 0;
  int totalSelesai = 0;

  @override
  void initState() {
    super.initState();
    _loadNamaUser();
    _fetchWeather();
    _fetchDashboardData();
  }

  Future<void> _loadNamaUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Fallback jaga-jaga kalau key-nya beda
      namaLengkap =
          prefs.getString('nama_lengkap') ??
          prefs.getString('namaLengkap') ??
          'Admin DLH';
    });
  }

  Future<void> _fetchWeather() async {
    try {
      const String url =
          "https://api.open-meteo.com/v1/forecast?latitude=-5.4254&longitude=105.258&current_weather=true";
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final current = data['current_weather'];
        double temperature = current['temperature'];
        int weatherCode = current['weathercode'];
        String desc = "Cerah";
        String icon = "01d";
        switch (weatherCode) {
          case 0:
            desc = "Cerah";
            icon = "01d";
            break;
          case 1:
          case 2:
            desc = "Berawan Sebagian";
            icon = "02d";
            break;
          case 3:
            desc = "Mendung";
            icon = "03d";
            break;
          case 45:
          case 48:
            desc = "Kabut";
            icon = "50d";
            break;
          case 51:
          case 53:
          case 55:
          case 56:
          case 57:
            desc = "Gerimis";
            icon = "09d";
            break;
          case 61:
          case 63:
          case 65:
          case 66:
          case 67:
          case 80:
          case 81:
          case 82:
            desc = "Hujan";
            icon = "10d";
            break;
          case 95:
          case 96:
          case 99:
            desc = "Badai Petir";
            icon = "11d";
            break;
          default:
            desc = "Tidak Diketahui";
            icon = "04d";
        }

        if (mounted) {
          setState(() {
            temp = "${temperature.round()}°C";
            weatherDesc = desc;
            weatherIcon = icon;
          });
        }
      } else {
        if (mounted) setState(() => weatherDesc = "Gagal memuat");
      }
    } catch (e) {
      if (mounted) setState(() => weatherDesc = "Koneksi terputus");
      debugPrint("Error Weather API: $e");
    }
  }

  Future<void> _fetchDashboardData() async {
    try {
      final url = Uri.parse('${ApiService.baseUrl}/laporan');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        int cMenunggu = 0;
        int cTervalidasi = 0;
        int cDiproses = 0;
        int cSelesai = 0;
        for (var item in data) {
          String dbStatus = (item['status'] ?? '').toString().toLowerCase();
          if (dbStatus == 'menunggu') {
            cMenunggu++;
          } else if (dbStatus == 'tervalidasi' || dbStatus == 'ditugaskan') {
            cTervalidasi++;
          } else if (dbStatus == 'diproses' || dbStatus == 'pending') {
            cDiproses++;
          } else if (dbStatus == 'selesai') {
            cSelesai++;
          }
        }

        if (mounted) {
          setState(() {
            totalMenunggu = cMenunggu;
            totalTervalidasi = cTervalidasi;
            totalDiproses = cDiproses;
            totalSelesai = cSelesai;
            isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
      debugPrint("Error Fetch Dashboard: $e");
    }
  }

  Widget _buildStatCard(
    String title,
    String count,
    Color color,
    String assetPath,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                assetPath,
                width: 32,
                height: 32,
                errorBuilder: (c, e, s) => const Icon(
                  Icons.broken_image,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              Text(
                count,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: cyanAccent,
      backgroundColor: primaryColor,
      onRefresh: () async {
        await _fetchWeather();
        await _fetchDashboardData();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(
          left: 15,
          right: 15,
          top: 20,
          bottom: 120,
        ),
        children: [
          const SizedBox(height: 15),
          const HeadersApp(),
          const SizedBox(height: 30),
          Container(
            margin: const EdgeInsets.only(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/icon/cloudy.png',
                  height: 50,
                  errorBuilder: (context, error, stackTrace) => Image.network(
                    'https://openweathermap.org/img/wn/$weatherIcon@2x.png',
                    height: 50,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text("$temp ", style: text12WhiteBold),
                        Text(
                          weatherDesc,
                          style: text12WhiteBold.copyWith(color: cyanAccent),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text("Bandar Lampung", style: text12WhiteBold),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.only(left: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 3),
                    child: Text(
                      "Hallo 👋 $namaLengkap, Selamat Datang",
                      style: text12WhiteBold,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              const SizedBox(width: 10),
              Container(width: 4, height: 18, color: goldColor),
              const SizedBox(width: 10),
              const Text(
                "Ringkasan Statistik Laporan",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: whiteColor,
                ),
              ),
            ],
          ),
          if (isLoading)
            const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(color: cyanAccent),
              ),
            )
          else
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard(
                  "Menunggu\nValidasi",
                  totalMenunggu.toString(),
                  const Color(0xFFF39C12),
                  'assets/images/icon/personal-information.png',
                ),
                _buildStatCard(
                  "Laporan\nTervalidasi",
                  totalTervalidasi.toString(),
                  const Color(0xFF2980B9),
                  'assets/images/icon/report.png',
                ),
                _buildStatCard(
                  "Sedang\nDitangani",
                  totalDiproses.toString(),
                  const Color(0xFF2E8EAA),
                  'assets/images/icon/analysist.png',
                ),
                _buildStatCard(
                  "Telah\nDiselesaikan",
                  totalSelesai.toString(),
                  const Color(0xFF108D2E),
                  'assets/images/icon/document.png',
                ),
              ],
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
