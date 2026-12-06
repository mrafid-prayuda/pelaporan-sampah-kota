import 'dart:convert';
import 'package:apps/screens/super_admin_screen/dashboard_super_admin.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:flutter/services.dart';

class ComponentFormBuatAkunPegawai extends StatefulWidget {
  const ComponentFormBuatAkunPegawai({super.key});

  @override
  State<ComponentFormBuatAkunPegawai> createState() =>
      _ComponentFormBuatAkunPegawaiState();
}

class _ComponentFormBuatAkunPegawaiState
    extends State<ComponentFormBuatAkunPegawai> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController idController = TextEditingController();
  TextEditingController namaController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController noHpController = TextEditingController();

  String? selectedJenisKelamin;
  String? selectedJabatan;

  final List<String> jenisKelaminList = ['Laki - laki', 'Perempuan'];
  final List<String> jabatanList = [
    'Admin DLH',
    'Kepala UPT',
    'Petugas',
  ];

  void tampilkanKonfirmasi() {
    if (_formKey.currentState!.validate()) {
      if (selectedJenisKelamin == null || selectedJabatan == null) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.warning,
          animType: AnimType.bottomSlide,
          title: 'Perhatian',
          desc: 'Jenis Kelamin dan Jabatan wajib dipilih!',
          btnOkOnPress: () {},
          btnOkColor: Colors.orange,
        ).show();
        return;
      }

      AwesomeDialog(
        context: context,
        dialogType: DialogType.info,
        animType: AnimType.bottomSlide,
        dismissOnTouchOutside: true,
        dismissOnBackKeyPress: true,
        title: 'Konfirmasi',
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        desc: 'Yakin semua Data sudah benar?',
        btnCancelText: 'Batalkan',
        btnCancelColor: activeColor,
        btnCancelOnPress: () {},
        btnOkText: 'Benar',
        btnOkColor: const Color(0xFF00838F),
        btnOkOnPress: () {
          prosesBuatAkun();
        },
      ).show();
    }
  }

  Future<void> prosesBuatAkun() async {
    String roleDb = '';
    if (selectedJabatan == 'Admin DLH') {
      roleDb = 'admin';
    } else if (selectedJabatan == 'Kepala UPT') {
      roleDb = 'kepala_upt';
    } else if (selectedJabatan == 'Petugas') {
      roleDb = 'petugas';
    }

    try {
      final url = Uri.parse('${ApiService.baseUrl}/superadmin/buat-akun');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id_pegawai': idController.text,
          'nama_lengkap': namaController.text,
          'email': emailController.text,
          'password': passwordController.text,
          'no_handphone': noHpController.text,
          'jenis_kelamin': selectedJenisKelamin,
          'jabatan': selectedJabatan,
          'role': roleDb,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Berhasil!',
          titleTextStyle: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          desc: 'Akun Berhasil Dibuat!',
          btnOkText: 'Lanjutkan',
          btnOkColor: const Color(0xFF00838F),
          btnOkOnPress: () {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const DashboardSuperAdminScreen(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                transitionDuration: const Duration(milliseconds: 500),
              ),
            );
          },
        ).show();
      } else {
        if (!mounted) return;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          title: 'Gagal',
          desc: responseData['message'] ?? 'Terjadi kesalahan',
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
        ).show();
      }
    } catch (e) {
      if (!mounted) return;
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'Error Jaringan',
        desc: 'Tidak dapat terhubung ke server',
        btnOkOnPress: () {},
        btnOkColor: Colors.red,
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(
          left: 10,
          right: 10,
          top: 15,
          bottom: 125,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: whiteColor, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                child: Column(
                  children: [
                    Text(
                      "Form Tambah Akun",
                      style: text14WhiteBold.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: whiteColor, thickness: 1),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Nomor ID", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: idController,
                        cursorColor: whiteColor,
                        style: text14WhiteBold,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Masukkan ID...',
                          hintStyle: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                          prefixIcon: const Icon(
                            Icons.assignment_rounded,
                            size: 24,
                            color: cyanAccent,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 2,
                            ),
                          ),
                          errorStyle: const TextStyle(color: Colors.redAccent),
                        ),
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (value) {
                          FocusScope.of(context).nextFocus();
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) =>
                            value!.isEmpty ? 'ID tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 15),
                      const Text("Nama Lengkap", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: namaController,
                        cursorColor: whiteColor,
                        style: text14WhiteBold,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Nama...',
                          hintStyle: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                          prefixIcon: const Icon(
                            Icons.assignment_ind_rounded,
                            size: 24,
                            color: cyanAccent,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 2,
                            ),
                          ),
                          errorStyle: const TextStyle(color: Colors.redAccent),
                        ),
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (value) {
                          FocusScope.of(context).nextFocus();
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z ]'),
                          ),
                        ],
                        validator: (value) =>
                            value!.isEmpty ? 'Nama tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 15),
                      const Text("Alamat Email", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        style: text14WhiteBold,
                        cursorColor: whiteColor,
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Email...',
                          hintStyle: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                          prefixIcon: const Icon(
                            Icons.mail_rounded,
                            size: 24,
                            color: cyanAccent,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 2,
                            ),
                          ),
                          errorStyle: const TextStyle(color: Colors.redAccent),
                        ),
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (value) {
                          FocusScope.of(context).nextFocus();
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email wajib diisi';
                          }
                          final emailRegex = RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          );
                          if (!emailRegex.hasMatch(value)) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      const Text("Password", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordController,
                        cursorColor: whiteColor,
                        style: text14WhiteBold,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Password...',
                          hintStyle: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                          prefixIcon: const Icon(
                            Icons.lock_person_rounded,
                            size: 24,
                            color: cyanAccent,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 2,
                            ),
                          ),
                          errorStyle: const TextStyle(color: Colors.redAccent),
                        ),
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (value) {
                          FocusScope.of(context).nextFocus();
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9]'),
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password wajib diisi';
                          }
                          if (value.length < 8) return 'Minimal 8 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      const Text("Nomor Handphone", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: noHpController,
                        keyboardType: TextInputType.phone,
                        cursorColor: whiteColor,
                        style: text14WhiteBold,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Nomor...',
                          hintStyle: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                          prefixIcon: const Icon(
                            Icons.tablet_android_rounded,
                            size: 24,
                            color: cyanAccent,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.redAccent,
                              width: 2,
                            ),
                          ),
                          errorStyle: const TextStyle(color: Colors.redAccent),
                        ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (value) {
                          FocusScope.of(context).unfocus();
                        },
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) => value!.isEmpty
                            ? 'Nomor HP tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 15),
                      const Text("Jenis Kelamin", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedJenisKelamin,
                        dropdownColor: tealColor,
                        borderRadius: BorderRadius.circular(10),
                        icon: Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: const Icon(
                            size: 30,
                            Icons.keyboard_arrow_down_rounded,
                            color: whiteColor,
                          ),
                        ),
                        style: text14WhiteBold,
                        decoration: InputDecoration(
                          hintText: 'Pilih Jenis Kelamin',
                          hintStyle: text16WhiteBold,
                          prefixIcon: const Icon(
                            Icons.article_rounded,
                            color: cyanAccent,
                            size: 24,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                        ),
                        items: jenisKelaminList.map((String val) {
                          return DropdownMenuItem(
                            value: val,
                            child: Text(val, style: text14WhiteBold),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedJenisKelamin = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 15),
                      const Text("Jabatan", style: text13WhiteBold),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedJabatan,
                        dropdownColor: tealColor,
                        borderRadius: BorderRadius.circular(10),
                        icon: Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: const Icon(
                            size: 30,
                            Icons.keyboard_arrow_down_rounded,
                            color: whiteColor,
                          ),
                        ),
                        style: text14WhiteBold,
                        decoration: InputDecoration(
                          hintText: 'Pilih Jabatan',
                          hintStyle: text16WhiteBold,
                          prefixIcon: const Icon(
                            Icons.assignment_rounded,
                            color: cyanAccent,
                            size: 24,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: whiteColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: goldColor,
                              width: 2,
                            ),
                          ),
                        ),
                        items: jabatanList.map((String val) {
                          return DropdownMenuItem(
                            value: val,
                            child: Text(val, style: text14WhiteBold),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedJabatan = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
                child: Column(
                  children: [
                    const Divider(color: whiteColor, thickness: 1),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => tampilkanKonfirmasi(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00838F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          "Simpan",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
