import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';

class KUPTBodyDetailPegawaiUPT extends StatefulWidget {
  const KUPTBodyDetailPegawaiUPT({super.key});

  @override
  State<KUPTBodyDetailPegawaiUPT> createState() =>
      _KUPTBodyDetailPegawaiUPTState();
}

class _KUPTBodyDetailPegawaiUPTState extends State<KUPTBodyDetailPegawaiUPT> {
  Map<String, dynamic> user = {};
  String namaUpt = "UPT";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      user = args['user'] ?? {};
      namaUpt = args['nama_upt'] ?? "UPT";
    }
  }

  Widget _buildInfoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: whiteColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: whiteColor, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.assignment_rounded, color: cyanColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value.isNotEmpty ? value : '-',
                  style: const TextStyle(
                    color: whiteColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_circle_left_outlined,
                    color: whiteColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                const Text(
                  "Detail Akun",
                  style: TextStyle(
                    color: whiteColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // BODY BISA DI-SCROLL
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  // FOTO PROFILE BESAR
                  Container(
                    width: 120,
                    height: 120,
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: silverColor,
                    ),
                    child: Image.asset('assets/images/icon/profile.png'),
                  ),
                  const SizedBox(height: 25),

                  // KOTAK BESAR DATA PEGAWAI
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ID PEGAWAI DI TENGAH
                        Center(
                          child: Text(
                            user['id_pegawai'] ?? '0000000000',
                            style: const TextStyle(
                              color: whiteColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Divider(color: whiteColor, thickness: 1.5),
                        const SizedBox(height: 15),

                        // DAFTAR FIELD DATA
                        _buildInfoField(
                          "Nama Lengkap",
                          user['nama_lengkap'] ?? '-',
                        ),
                        _buildInfoField("Alamat Email", user['email'] ?? '-'),
                        _buildInfoField(
                          "No. Handphone",
                          user['no_handphone'] ?? '-',
                        ),
                        _buildInfoField(
                          "Jenis Kelamin",
                          user['jenis_kelamin'] ?? 'Belum Diatur',
                        ),
                        _buildInfoField(
                          "Jabatan",
                          user['jabatan'] ?? 'Petugas Lapangan',
                        ),
                        _buildInfoField("Asal UPT", namaUpt),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
