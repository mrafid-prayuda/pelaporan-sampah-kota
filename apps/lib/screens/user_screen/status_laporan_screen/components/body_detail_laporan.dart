import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';

class BodyDetailLaporanUser extends StatefulWidget {
  final Map<String, dynamic> laporanData;
  const BodyDetailLaporanUser({super.key, required this.laporanData});

  @override
  State<BodyDetailLaporanUser> createState() => _BodyDetailLaporanUserState();
}

class _BodyDetailLaporanUserState extends State<BodyDetailLaporanUser> {
  bool isLoadingHapus = false;
  late Map<String, dynamic> rawData;
  late String serverBaseUrl;

  @override
  void initState() {
    super.initState();
    rawData = widget.laporanData['raw_data'] ?? widget.laporanData;
    serverBaseUrl = ApiService.baseUrl.replaceAll('/api', '');
  }

  Map<String, dynamic> _getStatusConfig(String status) {
    String s = status.toLowerCase();

    if (s == 'menunggu') {
      return {
        "iconPath": 'assets/images/icon/stopwatch.png',
        "color": const Color(0xFFF39C12),
        "label": "Menunggu Validasi",
      };
    } else if (s == 'tervalidasi' || s == 'ditugaskan') {
      return {
        "iconPath": 'assets/images/icon/checklist.png',
        "color": const Color(0xFF2980B9),
        "label":
            "Laporan Tervalidasi",
      };
    } else if (s == 'diproses' || s == 'pending') {
      return {
        "iconPath": 'assets/images/icon/timer.png',
        "color": const Color(0xFF2E8EAA),
        "label": "Sedang Ditangani Petugas",
      };
    } else if (s == 'selesai') {
      return {
        "iconPath": 'assets/images/icon/check.png',
        "color": const Color(0xFF108D2E),
        "label": "Telah Ditangani",
      };
    } else if (s == 'ditolak') {
      return {
        "iconPath": 'assets/images/icon/remove.png',
        "color": const Color(0xFFE5272A),
        "label": "Laporan Ditolak",
      };
    } else {
      return {
        "iconPath": 'assets/images/icon/information.png',
        "color": Colors.grey,
        "label": status.isNotEmpty ? status : "Status Tidak Diketahui",
      };
    }
  }

  Future<void> _bukaGoogleMaps(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Error',
        desc: 'Tidak dapat membuka Google Maps',
        btnOkOnPress: () {},
      ).show();
    }
  }

  Future<void> _hapusLaporan() async {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Konfirmasi Hapus',
      desc:
          'Apakah Anda yakin ingin menghapus laporan ini? Data akan hilang permanen.',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Hapus',
      btnCancelColor: Colors.grey,
      btnOkColor: deleteButton,
      btnCancelOnPress: () {},
      btnOkOnPress: () async {
        setState(() => isLoadingHapus = true);
        try {
          final url = Uri.parse(
            '${ApiService.baseUrl}/laporan/hapus/${rawData['_id']}',
          );
          final response = await http.delete(url);

          if (response.statusCode == 200) {
            if (!mounted) return;
            AwesomeDialog(
              context: context,
              dialogType: DialogType.success,
              animType: AnimType.bottomSlide,
              dismissOnTouchOutside: false,
              dismissOnBackKeyPress: false,
              title: 'Berhasil',
              desc: 'Laporan Anda telah berhasil dihapus!',
              btnOkText: 'Selesai',
              btnOkColor: const Color(0xFF00838F),
              btnOkOnPress: () {
                Navigator.pop(context, true);
              },
            ).show();
          } else {
            _showErrorDialog("Gagal menghapus laporan dari server.");
          }
        } catch (e) {
          _showErrorDialog("Terjadi kesalahan jaringan.");
        }
        setState(() => isLoadingHapus = false);
      },
    ).show();
  }

  void _showErrorDialog(String pesan) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      title: 'Perhatian',
      desc: pesan,
      btnOkColor: Colors.red,
      btnOkOnPress: () {},
    ).show();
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
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(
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

  Widget _buildDetailItem(String title, Widget content) {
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
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: content,
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    List fotoList = rawData['foto'] ?? [];
    List videoList = rawData['video'] ?? [];
    String dbStatus = rawData['status'] ?? 'Menunggu';
    var statusConf = _getStatusConfig(dbStatus);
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
                  "Detail Laporan Saya",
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
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Container(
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
                        widget.laporanData['id_laporan'] ?? 'LP000000',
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
                    _buildDetailItem(
                      "Judul Laporan",
                      Text(
                        widget.laporanData['judul'] ?? '-',
                        style: text14WhiteBold,
                      ),
                    ),
                    _buildDetailItem(
                      "Detail Alamat",
                      Text(
                        widget.laporanData['lokasi'] ?? '-',
                        style: text14WhiteBold,
                      ),
                    ),
                    _buildDetailItem(
                      "Titik Lokasi",
                      InkWell(
                        onTap: () => _bukaGoogleMaps(
                          (rawData['latitude'] as num).toDouble(),
                          (rawData['longitude'] as num).toDouble(),
                        ),
                        child: Text(
                          "https://www.google.com/maps/search/?api=1&query=${rawData['latitude']},${rawData['longitude']}",
                          style: const TextStyle(
                            color: tagColor,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            decorationColor: tagColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    _buildDetailItem(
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
                                      onTap: () =>
                                          _showPreviewMedia(filename, false),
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
                    _buildDetailItem(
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
                    _buildDetailItem(
                      "Status Laporan",
                      Row(
                        children: [
                          Image.asset(
                            statusConf['iconPath'],
                            height: 24,
                            errorBuilder: (c, e, s) =>
                                Icon(Icons.info, color: statusConf['color']),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              statusConf['label'],
                              style: text14WhiteBold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildDetailItem(
                      "Tanggal Dibuat",
                      Text(
                        "${widget.laporanData['hari']} ${widget.laporanData['tanggal']}",
                        style: const TextStyle(
                          color: whiteColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Divider(color: whiteColor, thickness: 2),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isLoadingHapus ? null : _hapusLaporan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: deleteButton,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isLoadingHapus
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: whiteColor,
                                  strokeWidth: 3,
                                ),
                              )
                            : const Text(
                                "Hapus Laporan",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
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
    if (!isInitialized) {
      return const Center(child: CircularProgressIndicator(color: cyanAccent));
    }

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
