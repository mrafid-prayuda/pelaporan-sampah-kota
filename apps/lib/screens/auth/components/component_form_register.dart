import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/screens/auth/login_screen.dart';
import 'package:apps/service/api_service.dart';

class ComponentFormRegister extends StatefulWidget {
  const ComponentFormRegister({super.key});

  @override
  State<ComponentFormRegister> createState() => _ComponentFormRegisterState();
}

class _ComponentFormRegisterState extends State<ComponentFormRegister> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController namaController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  bool _obscureTextPass = true;
  bool _obscureTextConfirm = true;

  Future<void> prosesRegister() async {
    if (_formKey.currentState!.validate()) {
      try {
        final url = Uri.parse('${ApiService.baseUrl}/auth/register');

        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'nama_lengkap': namaController.text,
            'email': emailController.text,
            'password': passwordController.text,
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
            title: 'Berhasil Mendaftar',
            titleTextStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            desc: 'Akun Anda berhasil Terdaftar!',
            btnOkText: 'Lanjutkan',
            btnOkColor: blueAccent,
            btnOkOnPress: () {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const LoginScreen(),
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
            dismissOnTouchOutside: false,
            dismissOnBackKeyPress: false,
            title: 'Gagal',
            titleTextStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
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
          dismissOnTouchOutside: false,
          dismissOnBackKeyPress: false,
          title: 'Error Jaringan',
          titleTextStyle: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          desc: 'Tidak dapat terhubung ke server',
          btnOkOnPress: () {},
          btnOkColor: Colors.red,
        ).show();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Container(
            child: TextFormField(
              controller: namaController,
              textInputAction: TextInputAction.next,
              cursorColor: whiteColor,
              style: text14WhiteBold,
              decoration: InputDecoration(
                labelText: 'Masukkan Nama Lengkap',
                labelStyle: text14WhiteBold.copyWith(color: Colors.white70),
                prefixIcon: const Icon(
                  Icons.assignment_rounded,
                  size: 24,
                  color: whiteColor,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: goldColor, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 2,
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
              validator: (value) =>
                  value!.isEmpty ? 'Nama tidak boleh kosong' : null,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            child: TextFormField(
              controller: emailController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.emailAddress,
              cursorColor: whiteColor,
              style: text14WhiteBold,
              decoration: InputDecoration(
                labelText: 'Masukkan Alamat Email',
                labelStyle: text14WhiteBold.copyWith(color: Colors.white70),
                prefixIcon: const Icon(
                  Icons.mail_rounded,
                  size: 24,
                  color: whiteColor,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: goldColor, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 2,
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Email tidak boleh kosong';
                }
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(value)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            child: TextFormField(
              controller: passwordController,
              obscureText: _obscureTextPass,
              textInputAction: TextInputAction.next,
              cursorColor: whiteColor,
              style: text14WhiteBold,
              decoration: InputDecoration(
                labelText: 'Masukkan Password',
                labelStyle: text14WhiteBold.copyWith(color: Colors.white70),
                prefixIcon: const Icon(
                  Icons.lock_rounded,
                  size: 24,
                  color: whiteColor,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureTextPass ? Icons.visibility_off : Icons.visibility,
                    color: whiteColor,
                  ),
                  onPressed: () =>
                      setState(() => _obscureTextPass = !_obscureTextPass),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: goldColor, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 2,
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password tidak boleh kosong';
                }
                if (value.length < 8) return 'Password minimal 8 karakter';
                return null;
              },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            child: TextFormField(
              controller: confirmPasswordController,
              obscureText: _obscureTextConfirm,
              textInputAction: TextInputAction.done,
              cursorColor: whiteColor,
              style: text14WhiteBold,
              decoration: InputDecoration(
                labelText: 'Konfirmasi Password',
                labelStyle: text14WhiteBold.copyWith(color: Colors.white70),
                prefixIcon: const Icon(
                  Icons.lock_person_rounded,
                  size: 24,
                  color: whiteColor,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureTextConfirm
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: whiteColor,
                  ),
                  onPressed: () => setState(
                    () => _obscureTextConfirm = !_obscureTextConfirm,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: goldColor, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 2,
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
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Konfirmasi password wajib diisi';
                }
                if (value != passwordController.text) {
                  return 'Password tidak cocok';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 20),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            child: SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () => prosesRegister(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "SUBMIT",
                  style: TextStyle(
                    fontSize: 16,
                    color: primaryColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Sudah memiliki akun? ", style: text13WhiteBold),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const LoginScreen(),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                        transitionDuration: const Duration(milliseconds: 500),
                      ),
                    );
                  },
                  child: Text(
                    "Masuk Akun",
                    style: text13WhiteBold.copyWith(color: goldColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
