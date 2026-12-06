import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/screens/user_screen/beranda_screen/components/user_carausel.dart';
import 'package:apps/screens/user_screen/beranda_screen/components/menu_data_laporan.dart';

class BodyBerandaUser extends StatefulWidget {
  const BodyBerandaUser({super.key});

  @override
  State<BodyBerandaUser> createState() => _BodyBerandaUserState();
}

class _BodyBerandaUserState extends State<BodyBerandaUser> {
  String namaLengkap = "Memuat...";
  String temp = "--°C";
  String weatherDesc = "Memuat cuaca...";
  String weatherIcon = "04d"; // Default icon awan

  @override
  void initState() {
    super.initState();
    _loadNamaUser();
    _fetchWeather(); 
  }

  // Tarik Nama Asli dari Memori
  Future<void> _loadNamaUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      namaLengkap = prefs.getString('nama_lengkap') ?? 'User LaporBersih';
    });
  }

  // Tarik Cuaca (100% Gratis dari Open-Meteo)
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
            desc = "Cerah"; icon = "01d"; break;
          case 1:
          case 2:
            desc = "Berawan Sebagian"; icon = "02d"; break;
          case 3:
            desc = "Mendung"; icon = "03d"; break;
          case 45:
          case 48:
            desc = "Kabut"; icon = "50d"; break;
          case 51:
          case 53:
          case 55:
          case 56:
          case 57:
            desc = "Gerimis"; icon = "09d"; break;
          case 61:
          case 63:
          case 65:
          case 66:
          case 67:
          case 80:
          case 81:
          case 82:
            desc = "Hujan"; icon = "10d"; break;
          case 95:
          case 96:
          case 99:
            desc = "Badai Petir"; icon = "11d"; break;
          default:
            desc = "Tidak Diketahui"; icon = "04d";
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

  @override
  Widget build(BuildContext context) {
    return ListView(
      // ==========================================
      // FIX BUG: SCROLLING AREA LEGA
      // ==========================================
      physics: const BouncingScrollPhysics(), // Biar bisa ditarik dan mantul
      padding: const EdgeInsets.only(
        left: 15, 
        right: 15, 
        top: 20, 
        bottom: 120 // Kasih jarak bantal 120 pixel biar ga ketutup Nav Bar!
      ),
      children: [
        const SizedBox(height: 10),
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
        const SizedBox(height: 15),
        Container(
          margin: const EdgeInsets.only(left: 5),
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
        const SizedBox(height: 15),
        const UserCarausel(),
        const SizedBox(height: 25),
        const UserMenuDataLaporan(),
      ],
    );
  }
}