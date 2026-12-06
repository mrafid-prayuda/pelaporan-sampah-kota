import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:video_player/video_player.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';

class BodyPetugasKonfirmasiTugasSelesai extends StatefulWidget {
  const BodyPetugasKonfirmasiTugasSelesai({super.key});

  @override
  State<BodyPetugasKonfirmasiTugasSelesai> createState() =>
      _BodyPetugasKonfirmasiTugasSelesaiState();
}

class _BodyPetugasKonfirmasiTugasSelesaiState
    extends State<BodyPetugasKonfirmasiTugasSelesai> {
  Map<String, dynamic> tugasData = {};
  bool isInit = false;
  bool isSubmitting = false;

  File? _fotoFile;
  File? _videoFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isInit) {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        tugasData = args;
      }
      isInit = true;
    }
  }

  Future<void> _pickFoto() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _fotoFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? pickedFile = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 60),
    );
    if (pickedFile != null) {
      setState(() {
        _videoFile = File(pickedFile.path);
      });
    }
  }

  void _showPreviewMedia(File file, bool isVideo) {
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
                      ? LocalVideoPreviewWidget(videoFile: file)
                      : Image.file(file, fit: BoxFit.contain),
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

  Future<void> _submitPenyelesaian() async {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: false,
      dismissOnBackKeyPress: false,
      title: 'Konfirmasi Upload',
      desc: 'Yakin Data Upload Sudah Benar?',
      btnCancelText: 'Kembali',
      btnCancelColor: Colors.grey,
      btnCancelOnPress: () {},
      btnOkText: 'Benar',
      btnOkColor: const Color(0xFF108D2E),
      btnOkOnPress: () async {
        setState(() => isSubmitting = true);

        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getString('userId');
        final idLaporan = tugasData['_id'] ?? tugasData['id'];

        if (userId == null || idLaporan == null) {
          setState(() => isSubmitting = false);
          return;
        }

        try {
          final url = Uri.parse(
            '${ApiService.baseUrl}/laporan/$idLaporan/selesai-tugas',
          );
          var request = http.MultipartRequest('PUT', url);
          request.fields['id_petugas'] = userId;
          if (_fotoFile != null) {
            request.files.add(
              await http.MultipartFile.fromPath('foto_bukti', _fotoFile!.path),
            );
          }
          if (_videoFile != null) {
            request.files.add(
              await http.MultipartFile.fromPath(
                'video_bukti',
                _videoFile!.path,
              ),
            );
          }

          var streamedResponse = await request.send();
          var response = await http.Response.fromStream(streamedResponse);

          setState(() => isSubmitting = false);

          if (response.statusCode == 200) {
            if (mounted) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.success,
                animType: AnimType.bottomSlide,
                dismissOnTouchOutside: false,
                dismissOnBackKeyPress: false,
                title: 'Berhasil',
                desc: 'Berhasil Melakukan Konfirmasi Penyelesaian Tugas!',
                btnOkText: 'SELESAI',
                btnOkColor: const Color(0xFF108D2E),
                btnOkOnPress: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/dashboard-petugas',
                    (route) => false,
                  );
                },
              ).show();
            }
          } else {
            if (mounted) {
              AwesomeDialog(
                context: context,
                dialogType: DialogType.error,
                title: 'Gagal',
                desc: 'Gagal mengupload data. Coba lagi.',
                btnOkOnPress: () {},
              ).show();
            }
          }
        } catch (e) {
          setState(() => isSubmitting = false);
          if (mounted) {
            AwesomeDialog(
              context: context,
              dialogType: DialogType.error,
              title: 'Error',
              desc: 'Terjadi kesalahan jaringan.',
              btnOkOnPress: () {},
            ).show();
          }
        }
      },
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    String judulLaporan = tugasData['judul'] ?? 'Tanpa Judul';

    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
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
                      "Penyelesaian Tugas",
                      style: TextStyle(
                        color: whiteColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  judulLaporan,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: whiteColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: whiteColor, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            "Bukti Penyelesaian Tugas",
                            style: TextStyle(
                              color: whiteColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Divider(color: whiteColor, thickness: 1.5),
                        const SizedBox(height: 10),
                        Text(
                          _fotoFile == null
                              ? "Upload Foto (Wajib 1 Foto)"
                              : "Upload Foto",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton.icon(
                            onPressed: _fotoFile == null ? _pickFoto : null,
                            icon: const Icon(
                              Icons.assignment_add,
                              color: whiteColor,
                            ),
                            label: const Text(
                              "Upload Foto",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2C8494),
                              foregroundColor: whiteColor,
                              disabledBackgroundColor: Colors.grey.shade700,
                              disabledForegroundColor: whiteColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: _fotoFile == null
                                      ? whiteColor
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_fotoFile != null) ...[
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _showPreviewMedia(_fotoFile!, false),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: whiteColor,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                _fotoFile!.path.split('/').last,
                                style: const TextStyle(
                                  color: Color(0xFF2C8494),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Text(
                          _videoFile == null
                              ? "Upload Video (Opsional)"
                              : "Upload Video",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton.icon(
                            onPressed: _videoFile == null ? _pickVideo : null,
                            icon: const Icon(
                              Icons.assignment_add,
                              color: whiteColor,
                            ),
                            label: const Text(
                              "Upload Video",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2C8494),
                              foregroundColor: whiteColor,
                              disabledBackgroundColor: Colors.grey.shade700,
                              disabledForegroundColor: whiteColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(
                                  color: _videoFile == null
                                      ? whiteColor
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_videoFile != null) ...[
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _showPreviewMedia(_videoFile!, true),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: whiteColor,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                _videoFile!.path.split('/').last,
                                style: const TextStyle(
                                  color: Color(0xFF2C8494),
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        if (_fotoFile != null) ...[
                          Divider(
                            color: whiteColor,
                            thickness: 2,
                            radius: BorderRadius.circular(15),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _submitPenyelesaian,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF108D2E),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: const BorderSide(color: whiteColor),
                                ),
                              ),
                              child: const Text(
                                "KONFIRMASI",
                                style: TextStyle(
                                  color: whiteColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (isSubmitting)
            Container(
              color: Colors.black.withOpacity(0.6),
              child: const Center(
                child: CircularProgressIndicator(color: cyanAccent),
              ),
            ),
        ],
      ),
    );
  }
}

class LocalVideoPreviewWidget extends StatefulWidget {
  final File videoFile;
  const LocalVideoPreviewWidget({super.key, required this.videoFile});

  @override
  State<LocalVideoPreviewWidget> createState() =>
      _LocalVideoPreviewWidgetState();
}

class _LocalVideoPreviewWidgetState extends State<LocalVideoPreviewWidget> {
  late VideoPlayerController _controller;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.videoFile)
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
