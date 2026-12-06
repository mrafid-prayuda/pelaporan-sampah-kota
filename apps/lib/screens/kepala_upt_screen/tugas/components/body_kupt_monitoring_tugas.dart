import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyKUPTMonitoringProgressTugas extends StatefulWidget {
  const BodyKUPTMonitoringProgressTugas({super.key});

  @override
  State<BodyKUPTMonitoringProgressTugas> createState() =>
      _BodyKUPTMonitoringProgressTugasState();
}

class _BodyKUPTMonitoringProgressTugasState
    extends State<BodyKUPTMonitoringProgressTugas> {
  Map<String, dynamic> laporanData = {};
  late String serverBaseUrl;
  bool isInit = false;
  Timer? _refreshTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        laporanData = args;
        serverBaseUrl = ApiService.baseUrl.replaceAll('/api', '');
        _startAutoRefresh();
      }
      isInit = true;
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchProgressTugas(isSilent: true);
    });
  }

  Future<void> _fetchProgressTugas({bool isSilent = false}) async {
    final idLaporan = laporanData['_id'];
    if (idLaporan == null) return;

    try {
      final url = Uri.parse('${ApiService.baseUrl}/laporan/detail/$idLaporan');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final freshData = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            laporanData = freshData;
          });
        }
      }
    } catch (e) {
      // Silent error
    }
  }

  Map<String, dynamic> _getProgressStatusInfo(String localStatus) {
    String status = localStatus.toLowerCase();

    if (status == 'selesai') {
      return {
        "label": "Selesai",
        "color": const Color(0xFF108D2E),
        "catatan":
            "Petugas telah melakukan Konfirmasi penyelesaian Tugas Pengangkutan.",
      };
    } else {
      // Feedback
      return {
        "label": "Progress",
        "color": const Color(0xFF2E8EAA),
        "catatan":
            "Petugas belum mengkonfirmasi Penyelesaian Tugas Pengangkutan.",
      };
    }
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
    String judulLaporan = laporanData['judul'] ?? 'Tidak ada Judul';
    List<dynamic> listPetugas = laporanData['petugas'] ?? [];

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                const Text(
                  "Progress Penugasan",
                  style: TextStyle(
                    color: whiteColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Text(
              judulLaporan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: whiteColor,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 25),
          Expanded(
            child: RefreshIndicator(
              color: cyanAccent,
              backgroundColor: primaryColor,
              onRefresh: () => _fetchProgressTugas(isSilent: false),
              child: listPetugas.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: const Center(
                            child: Text(
                              "Belum ada Petugas yang ditugaskan.",
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: listPetugas.length,
                      itemBuilder: (context, index) {
                        var petugasItem = listPetugas[index];

                        var userObj = petugasItem['id_petugas'];
                        String nama = 'Anonim';
                        String noHp = '-';

                        if (userObj is Map) {
                          nama = userObj['nama_lengkap'] ?? 'Anonim';
                          noHp = userObj['no_handphone'] ?? '-';
                        }

                        String statusIndividual =
                            petugasItem['status_tugas'] ?? 'Menunggu';
                        var progressInfo = _getProgressStatusInfo(
                          statusIndividual,
                        );
                        String? fotoBukti = petugasItem['foto_bukti'];
                        String? videoBukti = petugasItem['video_bukti'];
                        bool isSelesai =
                            statusIndividual.toLowerCase() == 'selesai';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: whiteColor, width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          nama,
                                          style: const TextStyle(
                                            color: cyanAccent,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          noHp,
                                          style: const TextStyle(
                                            color: whiteColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: progressInfo['color'],
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                        color: whiteColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      progressInfo['label'],
                                      style: const TextStyle(
                                        color: whiteColor,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                "Catatan:",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                progressInfo['catatan'],
                                style: const TextStyle(
                                  color: whiteColor,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                              if (isSelesai &&
                                  (fotoBukti != null ||
                                      videoBukti != null)) ...[
                                const SizedBox(height: 15),

                                if (fotoBukti != null) ...[
                                  const Text(
                                    "Foto Bukti Penyelesaian:",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  InkWell(
                                    onTap: () =>
                                        _showPreviewMedia(fotoBukti, false),
                                    child: Text(
                                      fotoBukti,
                                      style: const TextStyle(
                                        color: cyanAccent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                ],

                                if (videoBukti != null) ...[
                                  const Text(
                                    "Video Bukti Penyelesaian:",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  InkWell(
                                    onTap: () =>
                                        _showPreviewMedia(videoBukti, true),
                                    child: Text(
                                      videoBukti,
                                      style: const TextStyle(
                                        color: cyanAccent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        );
                      },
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
