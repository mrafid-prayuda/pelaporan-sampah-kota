import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apps/components/colors.dart';

class DetailProfileKUPTScreen extends StatefulWidget {
  const DetailProfileKUPTScreen({super.key});
  static String routeName = '/kupt-detail-profile';

  @override
  State<DetailProfileKUPTScreen> createState() =>
      _DetailProfileKUPTScreenState();
}

class _DetailProfileKUPTScreenState extends State<DetailProfileKUPTScreen> {
  String idPegawai = "-";
  String namaLengkap = "Memuat...";
  String email = "-";
  String noHp = "-";
  String jenisKelamin = "-";
  String jabatan = "-";

  @override
  void initState() {
    super.initState();
    _loadDataProfile();
  }

  // Tarik Data dari Koper HP
  Future<void> _loadDataProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      idPegawai = prefs.getString('id_pegawai') ?? "0000000000";
      namaLengkap = prefs.getString('nama_lengkap') ?? "Tanpa Nama";
      email = prefs.getString('email') ?? "Tanpa Email";
      noHp = prefs.getString('no_handphone') ?? "Belum Diatur";
      jenisKelamin = prefs.getString('jenis_kelamin') ?? "Belum Diatur";
      jabatan = prefs.getString('jabatan') ?? "Kepala UPT";
    });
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
              const Icon(
                Icons.assignment_ind_outlined,
                color: cyanColor,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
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
    return Scaffold(
      backgroundColor: primaryColor,
      body: SafeArea(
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
                    "Detail Profile Saya",
                    style: TextStyle(
                      color: whiteColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: silverColor,
                      ),
                      child: Image.asset('assets/images/Icon/profile.png'),
                    ),
                    const SizedBox(height: 25),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: whiteColor, width: 1.5),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              idPegawai,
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
                          _buildInfoField("Nama Lengkap", namaLengkap),
                          _buildInfoField("Alamat Email", email),
                          _buildInfoField("No. Handphone", noHp),
                          _buildInfoField("Jenis Kelamin", jenisKelamin),
                          _buildInfoField("Jabatan", jabatan),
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
      ),
    );
  }
}
