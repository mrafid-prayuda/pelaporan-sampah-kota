import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/screens/user_screen/status_laporan_screen/components/component_data_riwayat.dart'
    show ComponentDataRiwayatLaporan;

class BodyStatusLaporan extends StatefulWidget {
  const BodyStatusLaporan({super.key});

  @override
  State<BodyStatusLaporan> createState() => _BodyStatusLaporanState();
}

class _BodyStatusLaporanState extends State<BodyStatusLaporan> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            child: const HeadersApp(),
          ),
          Container(
            margin: const EdgeInsets.only(top: 30, bottom: 25),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: goldColor),
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  child: const Text(
                    "Riwayat Laporan Anda",
                    style: text14WhiteBold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: const ComponentDataRiwayatLaporan()),
        ],
      ),
    );
  }
}
