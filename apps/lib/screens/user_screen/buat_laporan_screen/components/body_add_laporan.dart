import 'dart:io';
import 'dart:typed_data';
import 'package:latlong2/latlong.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:apps/components/colors.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:apps/service/api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/components/headers_app.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/screens/user_screen/user_dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

class BodyAddLaporan extends StatefulWidget {
  const BodyAddLaporan({super.key});

  @override
  State<BodyAddLaporan> createState() => _BodyAddLaporanState();
}

class _BodyAddLaporanState extends State<BodyAddLaporan> {
  TextEditingController judulController = TextEditingController();
  TextEditingController lokasiController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  final int maxFoto = 8;
  final int maxVideo = 2;

  List<XFile> listFoto = [];
  List<XFile> listVideo = [];

  bool isMapSelected = false;
  LatLng? selectedLocation;

  bool isLoadingKirim = false;

  void _validasiDanKirim() {
    if (judulController.text.trim().isEmpty) {
      _showWarningDialog("Judul Laporan tidak boleh kosong!");
      return;
    }
    if (lokasiController.text.trim().isEmpty) {
      _showWarningDialog("Detail Lokasi Penumpukkan tidak boleh kosong!");
      return;
    }
    if (!isMapSelected || selectedLocation == null) {
      _showWarningDialog("Harap tentukan Titik Lokasi pada Peta!");
      return;
    }
    if (listFoto.isEmpty) {
      _showWarningDialog("Wajib melampirkan minimal 1 Foto bukti laporan!");
      return;
    }

    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: true,
      title: 'Kirimkan Laporan?',
      desc: 'Yakin Semua Data Sudah Benar?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Kirim',
      btnCancelColor: Colors.grey,
      btnOkColor: const Color(0xFF00838F),
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        _eksekusiKirimKeServer();
      },
    ).show();
  }

  Future<void> _eksekusiKirimKeServer() async {
    setState(() => isLoadingKirim = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId') ?? '';
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiService.baseUrl}/laporan/buat'),
      );
      request.fields['user_id'] = userId;
      request.fields['judul'] = judulController.text;
      request.fields['lokasi_detail'] = lokasiController.text;
      request.fields['latitude'] = selectedLocation!.latitude.toString();
      request.fields['longitude'] = selectedLocation!.longitude.toString();

      for (var foto in listFoto) {
        request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
      }
      for (var video in listVideo) {
        request.files.add(
          await http.MultipartFile.fromPath('video', video.path),
        );
      }
      var response = await request.send();
      setState(() => isLoadingKirim = false);
      if (response.statusCode == 201) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Berhasil Dikirimkan',
          desc:
              'Laporan Anda berhasil dikirimkan kepada Dinas Lingkungan Hidup Kota Bandar Lampung',
          btnOkText: 'Selesai',
          btnOkColor: const Color(0xFF00838F),
          btnOkOnPress: () {
            setState(() {
              judulController.clear();
              lokasiController.clear();
              listFoto.clear();
              listVideo.clear();
              isMapSelected = false;
              selectedLocation = null;
            });
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const UserDashboardScreen(initialIndex: 2),
              ),
              (route) => false,
            );
          },
        ).show();
      } else {
        _showWarningDialog(
          "Gagal mengirim laporan. Status: ${response.statusCode}",
        );
      }
    } catch (e) {
      setState(() => isLoadingKirim = false);
      _showWarningDialog("Terjadi kesalahan jaringan atau server mati!");
    }
  }

  void _showWarningDialog(String pesan) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Perhatian',
      desc: pesan,
      btnOkColor: Colors.orange,
      btnOkOnPress: () {},
    ).show();
  }

  Future<void> _showMapPicker() async {
    LatLng initialLoc = selectedLocation ?? const LatLng(-5.4294, 105.2615);

    final LatLng? result = await showDialog<LatLng>(
      context: context,
      barrierDismissible: false,
      builder: (context) => MapPickerDialog(initialLocation: initialLoc),
    );

    if (result != null) {
      setState(() {
        selectedLocation = result;
        isMapSelected = true;
      });
    }
  }

  Future<void> _bukaGoogleMaps() async {
    if (selectedLocation != null) {
      final url = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${selectedLocation!.latitude},${selectedLocation!.longitude}',
      );

      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        _showWarningDialog("Tidak dapat membuka Google Maps di perangkat ini!");
      }
    }
  }

  Future<XFile> _addWatermarkToImage(XFile originalFile) async {
    try {
      final File file = File(originalFile.path);
      final Uint8List bytes = await file.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return originalFile;

      DateTime now = DateTime.now();
      String timeText = DateFormat('HH:mm').format(now);
      String dateText = DateFormat('dd/MM/yyyy').format(now);

      int xPos = 40;
      int yPosTime = image.height - 140;
      int yPosDate = image.height - 80;

      img.drawString(
        image,
        timeText,
        font: img.arial48,
        x: xPos + 2,
        y: yPosTime + 2,
        color: img.ColorRgb8(0, 0, 0),
      );
      img.drawString(
        image,
        timeText,
        font: img.arial48,
        x: xPos,
        y: yPosTime,
        color: img.ColorRgb8(255, 255, 255),
      );
      img.drawString(
        image,
        dateText,
        font: img.arial48,
        x: xPos + 2,
        y: yPosDate + 2,
        color: img.ColorRgb8(0, 0, 0),
      );
      img.drawString(
        image,
        dateText,
        font: img.arial48,
        x: xPos,
        y: yPosDate,
        color: img.ColorRgb8(255, 255, 255),
      );
      final List<int> watermarkedBytes = img.encodeJpg(image, quality: 85);
      final Directory tempDir = await getTemporaryDirectory();
      final String tempPath =
          '${tempDir.path}/watermarked_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File watermarkedFile = File(tempPath);
      await watermarkedFile.writeAsBytes(watermarkedBytes);

      return XFile(watermarkedFile.path);
    } catch (e) {
      debugPrint("Gagal membuat watermark: $e");
      return originalFile;
    }
  }

  Future<void> _pickMedia(bool isVideo, ImageSource source) async {
    Navigator.pop(context);
    try {
      if (isVideo) {
        final XFile? video = await _picker.pickVideo(
          source: source,
          maxDuration: const Duration(minutes: 2),
        );
        if (video != null) {
          setState(() {
            listVideo.add(video);
          });
        }
      } else {
        final XFile? image = await _picker.pickImage(
          source: source,
          imageQuality: 50,
          maxWidth: 1080,
        );
        if (image != null) {
          XFile finalImage = image;

          if (source == ImageSource.camera) {
            finalImage = await _addWatermarkToImage(image);
          }
          setState(() {
            listFoto.add(finalImage);
          });
        }
      }
    } catch (e) {
      debugPrint("Error picking media: $e");
    }
  }

  void _showPickerMenu(bool isVideo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
          decoration: BoxDecoration(
            border: Border.all(color: whiteColor, width: 2),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isVideo ? "Pilih Sumber Video" : "Pilih Sumber Foto",
                style: text16WhiteBold,
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: cyanColor),
                title: Text(
                  isVideo ? "Ambil Video (Kamera)" : "Ambil Foto (Kamera)",
                  style: text14WhiteBold,
                ),
                onTap: () => _pickMedia(isVideo, ImageSource.camera),
              ),
              const Divider(color: Colors.white54),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: cyanColor,
                ),
                title: Text(
                  isVideo ? "Upload Video (Galeri)" : "Upload Foto (Galeri)",
                  style: text14WhiteBold,
                ),
                onTap: () => _pickMedia(isVideo, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPreviewPopUp(XFile file, bool isVideo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: whiteColor, width: 1.5),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Preview Media",
                    style: text16WhiteBold.copyWith(color: cyanColor),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: isVideo
                        ? VideoPreviewWidget(videoPath: file.path)
                        : Image.file(File(file.path), fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    file.name,
                    style: text12WhiteBold.copyWith(color: Colors.white70),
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
                        "Selesai",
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
          ),
        );
      },
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text13WhiteBold.copyWith(color: Colors.white70)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          cursorColor: whiteColor,
          style: text14WhiteBold,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: text14WhiteBold.copyWith(color: greyColor),
            prefixIcon: const Icon(Icons.assignment_rounded, color: cyanAccent),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: whiteColor, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: goldColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadButton(
    String baseLabel,
    bool isVideo,
    List<XFile> listData,
    int maxLimit,
  ) {
    int sisa = maxLimit - listData.length;
    String buttonText = listData.isEmpty
        ? baseLabel
        : "Tambahkan ${isVideo ? 'Video' : 'Foto'} ($sisa Tersisa)";
    bool isMaxedOut = listData.length >= maxLimit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Upload ${isVideo ? 'Video (Opsional)' : 'Foto'}",
          style: text13WhiteBold.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: isMaxedOut ? null : () => _showPickerMenu(isVideo),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(
              color: isMaxedOut
                  ? Colors.grey.shade400
                  : const Color(0xFFE1F5FE),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: whiteColor, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.assignment_rounded,
                  color: isMaxedOut ? Colors.grey : const Color(0xFF00838F),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    buttonText,
                    style: TextStyle(
                      color: isMaxedOut ? Colors.grey : const Color(0xFF00838F),
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (listData.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            "Preview ${isVideo ? 'Video' : 'Foto'}",
            style: text13WhiteBold.copyWith(color: cyanColor),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFE1F5FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: listData.map((file) {
                return InkWell(
                  onTap: () => _showPreviewPopUp(file, isVideo),
                  child: Text(
                    "${file.name},",
                    style: const TextStyle(
                      color: darkColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: 15),
            child: const HeadersApp(),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: goldColor),
                const SizedBox(width: 10),
                const Text(
                  "Buat Laporan Anda",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: whiteColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 1.5),
                borderRadius: BorderRadius.circular(15),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Form Pembuatan Laporan",
                        style: text14WhiteBold,
                      ),
                    ),
                    const Divider(color: whiteColor, thickness: 2),
                    const SizedBox(height: 10),
                    _buildTextField(
                      "Judul Laporan",
                      "Masukkan Judul...",
                      judulController,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      "Detail Lokasi",
                      "Masukkan Detail Lokasi...",
                      lokasiController,
                    ),
                    const SizedBox(height: 15),

                    Text(
                      "Pilih Titik Lokasi",
                      style: text13WhiteBold.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _showMapPicker,
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isMapSelected
                                ? Colors.greenAccent
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: isMapSelected && selectedLocation != null
                            ? IgnorePointer(
                                child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: selectedLocation!,
                                    initialZoom: 15.0,
                                    interactionOptions:
                                        const InteractionOptions(
                                          flags: InteractiveFlag.none,
                                        ),
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName:
                                          'com.laporbersih.app',
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          point: selectedLocation!,
                                          width: 40,
                                          height: 40,
                                          child: const Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 20,
                                            ),
                                            child: Icon(
                                              Icons.location_on,
                                              color: Colors.red,
                                              size: 40,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            : Image.network(
                                'https://i.stack.imgur.com/HILmr.png',
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),

                    if (isMapSelected && selectedLocation != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        "Link Tautan Google Maps",
                        style: text13WhiteBold.copyWith(color: cyanColor),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _bukaGoogleMaps,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE1F5FE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "https://www.google.com/maps/search/?api=1&query=${selectedLocation!.latitude},${selectedLocation!.longitude}",
                            style: const TextStyle(
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    _buildUploadButton("Ambil Foto", false, listFoto, maxFoto),
                    const SizedBox(height: 10),
                    _buildUploadButton(
                      "Ambil Video",
                      true,
                      listVideo,
                      maxVideo,
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 10,
                      ),
                      child: Divider(
                        thickness: 2,
                        color: whiteColor,
                        radius: BorderRadius.circular(15),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoadingKirim ? null : _validasiDanKirim,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00838F),
                          disabledBackgroundColor: const Color(
                            0xFF00838F,
                          ).withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isLoadingKirim
                            ? const SizedBox(
                                height: 25,
                                width: 25,
                                child: CircularProgressIndicator(
                                  color: whiteColor,
                                  strokeWidth: 3,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.assignment_add,
                                    color: whiteColor,
                                    size: 30,
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    "Kirimkan Laporan",
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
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

class MapPickerDialog extends StatefulWidget {
  final LatLng initialLocation;
  const MapPickerDialog({super.key, required this.initialLocation});

  @override
  State<MapPickerDialog> createState() => _MapPickerDialogState();
}

class _MapPickerDialogState extends State<MapPickerDialog> {
  late MapController _mapController;
  late LatLng _currentCenter;
  bool _isLoadingGPS = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _currentCenter = widget.initialLocation;
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingGPS = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showGpsWarning('GPS Anda belum dinyalakan!');
        setState(() => _isLoadingGPS = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showGpsWarning('Izin akses lokasi ditolak!');
          setState(() => _isLoadingGPS = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showGpsWarning('Izin lokasi diblokir permanen di pengaturan HP.');
        setState(() => _isLoadingGPS = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      LatLng myLoc = LatLng(position.latitude, position.longitude);

      _mapController.move(myLoc, 16.0);
      setState(() {
        _currentCenter = myLoc;
      });
    } catch (e) {
      _showGpsWarning('Gagal mendapatkan lokasi GPS.');
    }
    setState(() => _isLoadingGPS = false);
  }

  void _showGpsWarning(String pesan) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.bottomSlide,
      title: 'Akses Lokasi',
      desc: pesan,
      btnOkColor: Colors.orange,
      btnOkOnPress: () {},
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        width: double.infinity,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              color: primaryColor,
              child: Row(
                children: [
                  const Icon(Icons.map_rounded, color: cyanColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text("Pilih Titik Lokasi", style: text16WhiteBold),
                  ),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentCenter,
                      initialZoom: 15.0,
                      onPositionChanged: (camera, hasGesture) {
                        if (hasGesture) {
                          setState(() {
                            _currentCenter = camera.center;
                          });
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.laporbersih.app',
                      ),
                    ],
                  ),

                  const Padding(
                    padding: EdgeInsets.only(bottom: 40),
                    child: Icon(Icons.location_on, color: Colors.red, size: 50),
                  ),

                  Positioned(
                    bottom: 20,
                    right: 15,
                    child: FloatingActionButton(
                      backgroundColor: Colors.white,
                      onPressed: _isLoadingGPS ? null : _getCurrentLocation,
                      child: _isLoadingGPS
                          ? const CircularProgressIndicator(color: primaryColor)
                          : const Icon(
                              Icons.my_location_rounded,
                              color: primaryColor,
                              size: 30,
                            ),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(15),
              color: primaryColor,
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, _currentCenter);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00838F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Konfirmasi Lokasi",
                    style: TextStyle(
                      color: whiteColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoPreviewWidget extends StatefulWidget {
  final String videoPath;
  const VideoPreviewWidget({super.key, required this.videoPath});

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  late VideoPlayerController _controller;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoPath))
      ..initialize().then((_) {
        setState(() {
          isInitialized = true;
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
      return const Center(child: CircularProgressIndicator(color: cyanColor));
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
