import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';

class BodyDetailLaporanAdmin extends StatefulWidget {
  const BodyDetailLaporanAdmin({super.key});

  @override
  State<BodyDetailLaporanAdmin> createState() => _BodyDetailLaporanAdminState();
}

class _BodyDetailLaporanAdminState extends State<BodyDetailLaporanAdmin> {
  Map<String, dynamic> laporanData = {};
  late Map<String, dynamic> rawData;
  late String serverBaseUrl;

  bool isInit = false;
  bool isLoadingProses = false;
  String currentStatus = 'Menunggu';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        laporanData = args as Map<String, dynamic>;
        rawData = laporanData['raw_data'] ?? laporanData;
        currentStatus = laporanData['status'] ?? 'Menunggu';
      }
      serverBaseUrl = ApiService.baseUrl.replaceAll('/api', '');
      isInit = true;
    }
  }

  Map<String, dynamic> _getStatusConfig(String status) {
    String s = status.toLowerCase();

    if (s == 'menunggu') {
      return {
        "iconPath": 'assets/images/icon/stopwatch.png',
        "label": "Menunggu Validasi",
        "color": const Color(0xFFF39C12),
      };
    } else if (s == 'tervalidasi' || s == 'ditugaskan') {
      return {
        "iconPath": 'assets/images/icon/checklist.png',
        "label": "Laporan Tervalidasi",
        "color": const Color(0xFF2980B9),
      };
    } else if (s == 'diproses' || s == 'pending') {
      return {
        "iconPath": 'assets/images/icon/timer.png',
        "label": "Sedang Ditangani Petugas",
        "color": const Color(0xFF2E8EAA),
      };
    } else if (s == 'selesai') {
      return {
        "iconPath": 'assets/images/icon/check.png',
        "label": "Telah Ditangani",
        "color": const Color(0xFF108D2E),
      };
    } else if (s == 'ditolak') {
      return {
        "iconPath": 'assets/images/icon/remove.png',
        "label": "Laporan Ditolak",
        "color": const Color(0xFFE5272A),
      };
    } else {
      return {
        "iconPath": 'assets/images/icon/information.png',
        "label": status,
        "color": Colors.grey,
      };
    }
  }

  Future<void> _prosesUpdateStatus(
    String statusBaru,
    String pesanSukses,
  ) async {
    setState(() => isLoadingProses = true);
    try {
      final url = Uri.parse(
        '${ApiService.baseUrl}/laporan/${laporanData['_id']}/status',
      );
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': statusBaru}),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Berhasil',
          desc: pesanSukses,
          btnOkText: 'Selesai',
          btnOkColor: const Color(0xFF00838F),
          btnOkOnPress: () {
            setState(() {
              currentStatus = statusBaru;
            });
          },
        ).show();
      } else {
        _showInfo("Gagal", "Terjadi kesalahan saat mengupdate status.");
      }
    } catch (e) {
      _showInfo("Error", "Tidak dapat terhubung ke server.");
    }
    setState(() => isLoadingProses = false);
  }

  void _tanyaValidasi() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      title: 'Validasi Laporan?',
      desc: 'Yakin ingin memvalidasi dan menerima laporan ini?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Benar',
      btnCancelColor: Colors.grey,
      btnOkColor: cyanColor,
      btnCancelOnPress: () {},
      btnOkOnPress: () =>
          _prosesUpdateStatus('Tervalidasi', 'Laporan berhasil divalidasi!'),
    ).show();
  }

  void _tanyaTolak() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      title: 'Tolak Laporan?',
      desc: 'Yakin ingin menolak laporan ini?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Tolak',
      btnCancelColor: Colors.grey,
      btnOkColor: redColor,
      btnCancelOnPress: () {},
      btnOkOnPress: () =>
          _prosesUpdateStatus('Ditolak', 'Laporan berhasil ditolak.'),
    ).show();
  }

  void _kirimKeUPT() async {
    final result = await Navigator.pushNamed(
      context,
      '/admin-kirim-laporan-ke-upt',
      arguments: laporanData,
    );
    if (result == true) {
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  void _showInfo(String title, String desc) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      title: title,
      desc: desc,
      btnOkColor: cyanColor,
      btnOkOnPress: () {},
    ).show();
  }

  Future<void> _bukaGoogleMaps(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      _showInfo("Error", "Tidak dapat membuka Google Maps");
    }
  }

  Widget _buildBoxItem(
    String title,
    Widget content, {
    bool isWhiteBox = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: greyColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isWhiteBox ? whiteColor : Colors.transparent,
            border: Border.all(color: whiteColor, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: content,
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildActionButtons() {
    if (isLoadingProses) {
      return const Center(child: CircularProgressIndicator(color: cyanAccent));
    }

    String s = currentStatus.toLowerCase();

    if (s == 'menunggu') {
      return Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _tanyaValidasi,
                icon: const Icon(Icons.check_circle_rounded, color: whiteColor),
                label: const Text(
                  "Validasi",
                  style: TextStyle(
                    color: whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cyanColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _tanyaTolak,
                icon: const Icon(Icons.cancel_rounded, color: whiteColor),
                label: const Text(
                  "Tolak",
                  style: TextStyle(
                    color: whiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: redColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else if (s == 'tervalidasi') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: _kirimKeUPT,
          icon: const Icon(Icons.arrow_circle_right_rounded, color: whiteColor),
          label: const Text(
            "Kirimkan Laporan ke UPT",
            style: TextStyle(color: whiteColor, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: greenColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    } else if (s == 'ditugaskan') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => _showInfo(
            "Telah Diteruskan",
            "Laporan ini sedang dalam proses pengaturan jadwal oleh Kepala UPT.",
          ),
          icon: const Icon(Icons.assignment_ind, color: whiteColor),
          label: const Text(
            "Telah Diteruskan ke UPT",
            style: TextStyle(color: whiteColor, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2980B9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    } else if (s == 'ditolak') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => _showInfo(
            "Telah Ditolak",
            "Laporan ini telah ditolak oleh Admin DLH.",
          ),
          icon: const Icon(Icons.remove_circle_outline, color: whiteColor),
          label: const Text(
            "Laporan Telah Ditolak",
            style: TextStyle(color: whiteColor, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: redColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    } else if (s == 'diproses' || s == 'pending') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => _showInfo(
            "Sedang Ditangani",
            "Laporan ini telah dikonfirmasi dan sedang ditangani oleh Petugas Lapangan.",
          ),
          icon: const Icon(Icons.engineering, color: whiteColor),
          label: const Text(
            "Sedang Ditangani Petugas",
            style: TextStyle(color: whiteColor, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E8EAA),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    } else if (s == 'selesai') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => _showInfo(
            "Telah Ditangani",
            "Laporan ini telah selesai ditangani dengan baik.",
          ),
          icon: const Icon(Icons.check_circle, color: whiteColor),
          label: const Text(
            "Telah Ditangani",
            style: TextStyle(color: whiteColor, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF108D2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    }
    return const SizedBox();
  }

  void _showPreviewMedia(String filename, bool isVideo) {
    String fileUrl = '$serverBaseUrl/public/uploads/$filename';
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 20,
          ),
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(color: whiteColor, width: 1.5),
          ),
          child: Container(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Preview Media",
                  style: text16WhiteBold.copyWith(color: cyanAccent),
                ),
                const SizedBox(height: 15),
                Container(
                  height: MediaQuery.of(context).size.height * 0.55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: isVideo
                      ? NetworkVideoPreviewWidget(videoUrl: fileUrl)
                      : Image.network(
                          fileUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (c, e, s) => const Center(
                            child: Icon(
                              Icons.broken_image,
                              color: Colors.white,
                              size: 50,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 15),
                Text(
                  filename,
                  style: text12WhiteBold.copyWith(color: tagColor),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00838F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Tutup",
                      style: TextStyle(
                        color: whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (laporanData.isEmpty) {
      return const Scaffold(
        backgroundColor: primaryColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    var raw = laporanData['raw_data'] ?? {};
    var pengirim = raw['user_id'] ?? {};
    String namaPengirim = pengirim is Map
        ? (pengirim['nama_lengkap'] ?? laporanData['nama_pengirim'] ?? 'Anonim')
        : 'Anonim';
    String emailPengirim = pengirim is Map
        ? (pengirim['email'] ?? 'Memuat...')
        : 'Memuat...';
    String noHpPengirim = pengirim is Map
        ? (pengirim['no_handphone'] ?? 'Memuat...')
        : 'Memuat...';

    List fotoList = raw['foto'] ?? [];
    List videoList = raw['video'] ?? [];
    var statusConf = _getStatusConfig(currentStatus);
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context, true),
                  child: const Icon(
                    Icons.arrow_circle_left_outlined,
                    color: whiteColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 15),
                const Text(
                  "Detail Laporan Masuk",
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
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Column(
                children: [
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
                            laporanData['id_laporan'] ?? 'LP000000',
                            style: const TextStyle(
                              color: cyanAccent,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const Divider(color: whiteColor, thickness: 1),
                        const SizedBox(height: 10),
                        _buildBoxItem(
                          "Nama Pengirim",
                          Text(namaPengirim, style: text14WhiteBold),
                        ),
                        _buildBoxItem(
                          "Alamat Email",
                          Text(emailPengirim, style: text14WhiteBold),
                        ),
                        _buildBoxItem(
                          "No Handphone",
                          Text(noHpPengirim, style: text14WhiteBold),
                        ),
                        _buildBoxItem(
                          "Status Laporan",
                          Row(
                            children: [
                              Image.asset(
                                statusConf['iconPath'],
                                height: 24,
                                errorBuilder: (c, e, s) => Icon(
                                  Icons.info,
                                  color: statusConf['color'],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  statusConf['label'],
                                  style: TextStyle(
                                    color: darkColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          isWhiteBox: true,
                        ),
                        _buildBoxItem(
                          "Judul Laporan",
                          Text(
                            laporanData['judul'] ?? '-',
                            style: text14WhiteBold,
                          ),
                        ),
                        _buildBoxItem(
                          "Detail Alamat",
                          Text(
                            laporanData['lokasi'] ?? '-',
                            style: text14WhiteBold,
                          ),
                        ),
                        _buildBoxItem(
                          "Titik Lokasi",
                          InkWell(
                            onTap: () => _bukaGoogleMaps(
                              (raw['latitude'] as num).toDouble(),
                              (raw['longitude'] as num).toDouble(),
                            ),
                            child: Text(
                              "https://www.google.com/maps/search/?api=1&query=${raw['latitude']},${raw['longitude']}",
                              style: const TextStyle(
                                color: tagColor,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                decorationColor: tagColor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        _buildBoxItem(
                          "Upload Foto",
                          fotoList.isEmpty
                              ? const Text(
                                  "Tidak ada Foto yang di Upload",
                                  style: text14WhiteBold,
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: fotoList
                                      .map(
                                        (filename) => InkWell(
                                          onTap: () => _showPreviewMedia(
                                            filename,
                                            false,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Text(
                                              filename,
                                              style: const TextStyle(
                                                color: tagColor,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                        ),
                        _buildBoxItem(
                          "Upload Video",
                          videoList.isEmpty
                              ? const Text(
                                  "Tidak ada Video yang di Upload",
                                  style: text14WhiteBold,
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: videoList
                                      .map(
                                        (filename) => InkWell(
                                          onTap: () =>
                                              _showPreviewMedia(filename, true),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Text(
                                              filename,
                                              style: const TextStyle(
                                                color: tagColor,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                        ),
                        _buildBoxItem(
                          "Tanggal Dibuat",
                          Text(
                            laporanData['tanggal_lengkap'] ?? '-',
                            style: const TextStyle(
                              color: whiteColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Divider(
                          color: whiteColor,
                          thickness: 2,
                          radius: BorderRadius.circular(10),
                        ),
                        const SizedBox(height: 10),
                        _buildActionButtons(),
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

class NetworkVideoPreviewWidget extends StatefulWidget {
  final String videoUrl;
  const NetworkVideoPreviewWidget({super.key, required this.videoUrl});

  @override
  State<NetworkVideoPreviewWidget> createState() =>
      _NetworkVideoPreviewWidgetState();
}

class _NetworkVideoPreviewWidgetState extends State<NetworkVideoPreviewWidget> {
  late VideoPlayerController _controller;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {
          isInitialized = true;
          _controller.play();
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isInitialized)
      return const Center(child: CircularProgressIndicator(color: cyanAccent));
    return Stack(
      alignment: Alignment.center,
      children: [
        AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
        InkWell(
          onTap: () {
            setState(() {
              _controller.value.isPlaying
                  ? _controller.pause()
                  : _controller.play();
            });
          },
          child: CircleAvatar(
            radius: 30,
            backgroundColor: Colors.black45,
            child: Icon(
              _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ],
    );
  }
}
