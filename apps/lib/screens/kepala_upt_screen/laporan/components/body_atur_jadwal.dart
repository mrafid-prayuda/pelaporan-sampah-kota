import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyKUPTAturJadwalPetugas extends StatefulWidget {
  const BodyKUPTAturJadwalPetugas({super.key});

  @override
  State<BodyKUPTAturJadwalPetugas> createState() =>
      _BodyKUPTAturJadwalPetugasState();
}

class _BodyKUPTAturJadwalPetugasState extends State<BodyKUPTAturJadwalPetugas> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  List<String> selectedPetugasIds = [];
  Map<String, dynamic> laporanData = {};
  bool isInit = false;
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        laporanData = args['laporanData'] ?? {};
        selectedPetugasIds = List<String>.from(args['petugasIds'] ?? []);
      }
      isInit = true;
    }
  }

  String _formatDate(DateTime date) {
    List<String> hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    List<String> bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    String namaHari = hari[date.weekday - 1];
    String namaBulan = bulan[date.month - 1];
    return "$namaHari, ${date.day.toString().padLeft(2, '0')} $namaBulan ${date.year}";
  }

  Future<void> _pickDate() async {
    DateTime now = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 1),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00838F),
              onPrimary: whiteColor,
              onSurface: darkColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedTime = null;
      });
    }
  }

  Future<void> _pickTime() async {
    if (selectedDate == null) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        title: 'Pilih Tanggal',
        desc: 'Silakan pilih tanggal pemberangkatan terlebih dahulu.',
        btnOkColor: Colors.orange,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00838F),
              onPrimary: whiteColor,
              onSurface: darkColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      DateTime now = DateTime.now();
      bool isToday =
          selectedDate!.year == now.year &&
          selectedDate!.month == now.month &&
          selectedDate!.day == now.day;

      if (isToday) {
        if (picked.hour < now.hour ||
            (picked.hour == now.hour && picked.minute <= now.minute)) {
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            title: 'Waktu Tidak Valid',
            desc:
                'Waktu pemberangkatan untuk hari ini tidak boleh kurang dari atau sama dengan waktu saat ini.',
            btnOkColor: Colors.red,
            btnOkOnPress: () {},
          ).show();
          return;
        }
      }
      setState(() => selectedTime = picked);
    }
  }

  Future<void> _simpanJadwal() async {
    if (selectedDate == null || selectedTime == null) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        title: 'Form Belum Lengkap',
        desc: 'Pastikan Tanggal dan Waktu pemberangkatan telah diisi.',
        btnOkColor: Colors.orange,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    // PENANGANAN BUG ID LAPORAN KOSONG:
    // Coba ambil dari '_id', kalau null coba ambil dari 'id'
    final idLaporan = laporanData['_id'] ?? laporanData['id'];

    if (idLaporan == null) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Data Tidak Valid',
        desc:
            'Sistem tidak dapat menemukan ID Laporan ini. Pastikan Anda masuk dari halaman Daftar Laporan.',
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    String formattedDate =
        "${selectedDate!.day.toString().padLeft(2, '0')} ${_formatDate(selectedDate!).split(' ')[2].substring(0, 3)} ${selectedDate!.year}";
    String formattedTime = selectedTime!.format(context);

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse(
        '${ApiService.baseUrl}/laporan/$idLaporan/tugaskan',
      );
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'petugas_ids': selectedPetugasIds,
          'tgl_pengangkutan': formattedDate,
          'waktu_pengangkutan': formattedTime,
          'status': 'ditugaskan',
        }),
      );

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Jadwal Berhasil Diatur!',
          desc:
              'Penugasan telah dikirimkan. Menunggu konfirmasi dari Petugas Lapangan.',
          btnOkText: 'Selesai',
          btnOkColor: const Color(0xFF00838F),
          btnOkOnPress: () {
            // Karena alurnya: Detail -> Pilih Petugas -> Atur Jadwal,
            // kita pop 3x untuk kembali ke Halaman Daftar Laporan UPT
            Navigator.pop(context);
            Navigator.pop(context);
            Navigator.pop(context);
          },
        ).show();
      } else {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          title: 'Gagal Menyimpan',
          desc: 'Terjadi kesalahan saat mengatur jadwal.',
          btnOkColor: Colors.red,
          btnOkOnPress: () {},
        ).show();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Error Jaringan',
        desc: 'Tidak dapat terhubung ke server.',
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    String tglText = selectedDate == null
        ? "Pilih Tanggal"
        : _formatDate(selectedDate!);
    String timeText = selectedTime == null
        ? "Atur Waktu"
        : selectedTime!.format(context);

    return SafeArea(
      child: Stack(
        children: [
          Column(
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
                      "Atur Jadwal Petugas",
                      style: text16WhiteBold.copyWith(fontSize: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: whiteColor, width: 1.5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          "Form Input Jadwal",
                          style: text12WhiteBold.copyWith(fontSize: 15),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Divider(color: whiteColor, thickness: 1),
                      const SizedBox(height: 10),
                      const Text(
                        "Tanggal Pemberangkatan",
                        style: text12WhiteBold,
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(15),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: whiteColor, width: 1.5),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.article_rounded,
                                    size: 24,
                                    color: cyanAccent,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(tglText, style: text14WhiteBold),
                                ],
                              ),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: whiteColor,
                                size: 24,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Waktu Pemberangkatan",
                        style: text12WhiteBold,
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(15),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: whiteColor, width: 1.5),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.article_rounded,
                                size: 24,
                                color: cyanAccent,
                              ),
                              const SizedBox(width: 10),
                              Text(timeText, style: text14WhiteBold),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Divider(color: whiteColor, thickness: 1),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _simpanJadwal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF007B7B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: const Text(
                            "Simpan",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(color: cyanAccent),
              ),
            ),
        ],
      ),
    );
  }
}
