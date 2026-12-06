import 'dart:io';
import 'dart:convert'; // <--- WAJIB BUAT PARSING JSON
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http; // <--- WAJIB BUAT NEMBAK API
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/screens/auth/login_screen.dart';

class BodyEditProfileUser extends StatefulWidget {
  const BodyEditProfileUser({super.key});

  @override
  State<BodyEditProfileUser> createState() => _BodyEditProfileUserState();
}

class _BodyEditProfileUserState extends State<BodyEditProfileUser> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _selectedGender;
  String _fotoProfileDb = "assets/images/icon/profile.png";
  String _originalEmail = "";
  String _userId = ""; // <--- Buat nyimpen ID User yang lagi login

  File? _newImageFile;
  final ImagePicker _picker = ImagePicker();

  bool _isLoadingKirim = false; // <--- Buat animasi loading di tombol

  @override
  void initState() {
    super.initState();
    _loadDataProfile();
  }

  Future<void> _loadDataProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('userId') ?? '';
      _namaController.text = prefs.getString('nama_lengkap') ?? '';

      _originalEmail = prefs.getString('email') ?? '';
      _emailController.text = _originalEmail;

      String phone = prefs.getString('no_handphone') ?? '';
      if (phone != 'Belum Ditambahkan' && phone.isNotEmpty) {
        _phoneController.text = phone;
      }

      String gender = prefs.getString('jenis_kelamin') ?? '';
      if (gender == 'Laki-laki' || gender == 'Wanita' || gender == 'Unknown') {
        _selectedGender = gender;
      }

      _fotoProfileDb =
          prefs.getString('foto_profile') ?? 'assets/images/icon/profile.png';
    });
  }

  ImageProvider _getProfileImage() {
    if (_newImageFile != null) {
      return FileImage(_newImageFile!);
    }

    if (_fotoProfileDb.startsWith('assets/')) {
      return AssetImage(_fotoProfileDb);
    } else if (_fotoProfileDb.startsWith('http')) {
      return NetworkImage(_fotoProfileDb);
    } else {
      final serverBaseUrl = ApiService.baseUrl.replaceAll('/api', '');
      return NetworkImage('$serverBaseUrl/public/uploads/$_fotoProfileDb');
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 50,
      );
      if (image != null) {
        setState(() {
          _newImageFile = File(image.path);
        });
      }
    } catch (e) {
      debugPrint("Error pilih gambar: $e");
    }
  }

  void _showImagePickerOptions() {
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
            border: Border.all(color: whiteColor, width: 1.5),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Pilih Sumber Foto", style: text16WhiteBold),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: cyanColor),
                title: const Text(
                  "Ambil Gambar (Kamera)",
                  style: text14WhiteBold,
                ),
                onTap: () => _pickImage(ImageSource.camera),
              ),
              const Divider(color: Colors.white54),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: cyanColor,
                ),
                title: const Text(
                  "Pilih Gambar (Galeri)",
                  style: text14WhiteBold,
                ),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  void _konfirmasiEdit() {
    if (_namaController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.warning,
        title: 'Perhatian',
        desc: 'Nama dan Email tidak boleh kosong!',
        btnOkOnPress: () {},
      ).show();
      return;
    }

    AwesomeDialog(
      context: context,
      dialogType: DialogType.question,
      animType: AnimType.bottomSlide,
      dismissOnTouchOutside: true,
      title: 'Konfirmasi Edit',
      desc: 'Yakin semua Data sudah benar?',
      btnCancelText: 'Batal',
      btnOkText: 'Ya, Benar',
      btnCancelColor: Colors.grey,
      btnOkColor: const Color(0xFF00838F),
      btnCancelOnPress: () {},
      btnOkOnPress: () {
        _prosesSimpanData();
      },
    ).show();
  }

  // ==========================================
  // FUNGSI TEMBAK API KE BACKEND!
  // ==========================================
  Future<void> _prosesSimpanData() async {
    setState(() => _isLoadingKirim = true);

    try {
      var request = http.MultipartRequest(
        'PUT', // <--- Sesuai dengan rute router.put di NodeJS
        Uri.parse('${ApiService.baseUrl}/user/edit-profile/$_userId'),
      );

      // Masukkan Data Teks
      request.fields['nama_lengkap'] = _namaController.text.trim();
      request.fields['email'] = _emailController.text.trim();
      request.fields['no_handphone'] = _phoneController.text.trim();
      if (_selectedGender != null) {
        request.fields['jenis_kelamin'] = _selectedGender!;
      }

      // Masukkan File Foto jika User memilih foto baru
      if (_newImageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'foto_profile',
            _newImageFile!.path,
          ),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      var responseData = jsonDecode(response.body);

      setState(() => _isLoadingKirim = false);

      if (response.statusCode == 200) {
        // API Sukses! Update Memori HP dengan data dari Database!
        var updatedUser = responseData['user'];
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('nama_lengkap', updatedUser['nama_lengkap']);
        await prefs.setString('email', updatedUser['email']);
        await prefs.setString('no_handphone', updatedUser['no_handphone']);
        await prefs.setString('jenis_kelamin', updatedUser['jenis_kelamin']);
        await prefs.setString('foto_profile', updatedUser['foto_profile']);

        // Logika Pengecekan Perubahan Email Lu yang Jenius
        bool isEmailChanged = _emailController.text.trim() != _originalEmail;

        if (isEmailChanged) {
          if (!mounted) return;
          AwesomeDialog(
            context: context,
            dialogType: DialogType.success,
            animType: AnimType.bottomSlide,
            dismissOnTouchOutside: false,
            dismissOnBackKeyPress: false,
            title: 'Berhasil',
            desc:
                'Anda telah mengubah Alamat Email, harap melakukan Login kembali',
            btnOkText: 'Baiklah',
            btnOkColor: const Color(0xFF00838F),
            btnOkOnPress: () async {
              await prefs.clear(); // Bakar token
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ).show();
        } else {
          if (!mounted) return;
          AwesomeDialog(
            context: context,
            dialogType: DialogType.success,
            animType: AnimType.bottomSlide,
            dismissOnTouchOutside: false,
            dismissOnBackKeyPress: false,
            title: 'Berhasil',
            desc: 'Data Anda berhasil diperbaharui',
            btnOkText: 'Selesai',
            btnOkColor: const Color(0xFF00838F),
            btnOkOnPress: () {
              Navigator.pop(
                context,
                true,
              ); // <--- Lempar nilai 'true' buat trigger Refresh
            },
          ).show();
        }
      } else if (response.statusCode == 400) {
        // Kondisi jika Email udah dipakai orang lain
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          title: 'Gagal',
          desc: responseData['message'] ?? 'Email sudah terdaftar!',
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
        ).show();
      } else {
        throw Exception("Gagal mengupdate profile");
      }
    } catch (e) {
      setState(() => _isLoadingKirim = false);
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Error Server',
        desc: 'Terjadi kesalahan jaringan atau server sedang mati!',
        btnOkOnPress: () {},
        btnOkColor: Colors.red,
      ).show();
    }
  }

  Widget _buildTextField({
    required String label,
    required String hintText,
    required TextEditingController controller,
    bool isNumberOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: greyColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          cursorColor: cyanAccent,
          style: text14WhiteBold,
          keyboardType: isNumberOnly ? TextInputType.phone : TextInputType.text,
          inputFormatters: isNumberOnly
              ? [FilteringTextInputFormatter.digitsOnly]
              : [],
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              color: greyColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            prefixIcon: const Icon(Icons.assignment_rounded, color: cyanColor),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: whiteColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cyanAccent, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildDropdownGender() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Jenis Kelamin",
          style: TextStyle(
            color: greyColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedGender,
          dropdownColor: primaryColor,
          icon: const Icon(
            Icons.arrow_drop_down_circle_rounded,
            color: cyanAccent,
          ),
          style: text14WhiteBold,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.assignment_rounded, color: cyanColor),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: whiteColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cyanAccent, width: 2),
            ),
          ),
          hint: const Text(
            "Pilih Jenis Kelamin",
            style: TextStyle(
              color: greyColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          items: ["Laki-laki", "Wanita", "Unknown"].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value, style: text14WhiteBold),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedGender = newValue;
            });
          },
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                  "Detail Profil Saya",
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _showImagePickerOptions,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 25),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 65,
                            backgroundColor: const Color(0xFFADC8FF),
                            backgroundImage: _getProfileImage(),
                          ),
                        ),
                        Positioned(
                          bottom: 25,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: whiteColor, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit_document,
                              color: editButton,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor, width: 1.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          label: "Nama Lengkap",
                          hintText: "Masukkan Nama Lengkap",
                          controller: _namaController,
                        ),

                        _buildTextField(
                          label: "Alamat Email",
                          hintText: "Masukkan Alamat Email",
                          controller: _emailController,
                        ),

                        _buildTextField(
                          label: "No Handphone",
                          hintText: "Tambahkan No HP",
                          controller: _phoneController,
                          isNumberOnly: true,
                        ),

                        _buildDropdownGender(),

                        const SizedBox(height: 5),
                        const Divider(color: whiteColor, thickness: 1.5),
                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoadingKirim ? null : _konfirmasiEdit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00838F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _isLoadingKirim
                                ? const SizedBox(
                                    height: 25,
                                    width: 25,
                                    child: CircularProgressIndicator(
                                      color: whiteColor,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : const Text(
                                    "Konfirmasi Edit",
                                    style: TextStyle(
                                      color: whiteColor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                    ),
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
