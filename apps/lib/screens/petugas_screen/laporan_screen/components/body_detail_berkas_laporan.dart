import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';

class BodyDetailBerkasLaporanPetugas extends StatefulWidget {
  const BodyDetailBerkasLaporanPetugas({super.key});

  @override
  State<BodyDetailBerkasLaporanPetugas> createState() =>
      _BodyDetailBerkasLaporanPetugasState();
}

class _BodyDetailBerkasLaporanPetugasState
    extends State<BodyDetailBerkasLaporanPetugas> {
  Map<String, dynamic> laporanData = {};
  late Map<String, dynamic> rawData;
  late String serverBaseUrl;
  bool isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null) {
        laporanData = args as Map<String, dynamic>;
        rawData = laporanData['raw_data'] ?? laporanData;
      }
      serverBaseUrl = ApiService.baseUrl.replaceAll('/api', '');
      isInit = true;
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
        const SizedBox(height: 5),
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
        body: Center(child: CircularProgressIndicator(color: cyanAccent)),
      );
    }
    var raw = laporanData['raw_data'] ?? laporanData;
    var pengirim = raw['user_id'] ?? {};
    String namaPengirim = pengirim is Map
        ? (pengirim['nama_lengkap'] ?? laporanData['nama_pengirim'] ?? 'Anonim')
        : (laporanData['nama_pengirim'] ?? 'Anonim');
    String emailPengirim = pengirim is Map
        ? (pengirim['email'] ?? 'Tidak tersedia')
        : 'Tidak tersedia';
    String noHpPengirim = pengirim is Map
        ? (pengirim['no_handphone'] ?? 'Tidak tersedia')
        : 'Tidak tersedia';
    List fotoList = raw['foto'] ?? [];
    List videoList = raw['video'] ?? [];
    String tanggalDibuat =
        laporanData['tanggal_lengkap'] ??
        (raw['tanggal_dibuat'] != null
            ? raw['tanggal_dibuat'].toString().split('T')[0]
            : '-');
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
                  "Detail Berkas Laporan",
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
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            laporanData['id_laporan'] ??
                                raw['_id']
                                    .toString()
                                    .substring(0, 8)
                                    .toUpperCase(),
                            style: const TextStyle(
                              color: cyanAccent,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Divider(
                          color: whiteColor,
                          thickness: 2,
                          radius: BorderRadius.circular(10),
                        ),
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
                          "Judul Laporan",
                          Text(raw['judul'] ?? '-', style: text14WhiteBold),
                        ),
                        _buildBoxItem(
                          "Detail Alamat",
                          Text(
                            raw['lokasi_detail'] ?? '-',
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
                            tanggalDibuat,
                            style: const TextStyle(
                              color: whiteColor,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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
