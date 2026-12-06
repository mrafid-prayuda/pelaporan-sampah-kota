import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/service/api_service.dart';
import 'package:apps/screens/auth/register_screen.dart';

import 'package:apps/screens/user_screen/user_dashboard.dart';
import 'package:apps/screens/super_admin_screen/dashboard_super_admin.dart';
import 'package:apps/screens/admin_screen/dashboard_admin.dart';
import 'package:apps/screens/petugas_screen/dashboard_petugas.dart';
import 'package:apps/screens/kepala_upt_screen/dashboard_kepala_upt.dart';

class ComponentFormLogin extends StatefulWidget {
  const ComponentFormLogin({super.key});

  @override
  State<ComponentFormLogin> createState() => _ComponentFormLoginState();
}

class _ComponentFormLoginState extends State<ComponentFormLogin> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool _obscureText = true;

  Future<void> prosesLogin() async {
    if (_formKey.currentState!.validate()) {
      try {
        String? fcmToken;
        try {
          await Firebase.initializeApp(); 
          FirebaseMessaging messaging = FirebaseMessaging.instance;
          await messaging.requestPermission();
          fcmToken = await messaging.getToken().timeout(const Duration(seconds: 5));
          debugPrint("FCM Token didapat: $fcmToken");
        } catch (fcmError) {
          debugPrint("⚠️ Peringatan Gagal FCM: $fcmError");
          fcmToken = null; 
        }
        final url = Uri.parse('${ApiService.baseUrl}/auth/login');
        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': emailController.text,
            'password': passwordController.text,
            'fcmToken': fcmToken,
          }),
        );

        final responseData = jsonDecode(response.body);

        if (response.statusCode == 200) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', responseData['token']);
          await prefs.setString('userId', responseData['user']['id']);
          await prefs.setString('role', responseData['user']['role']);
          await prefs.setString(
            'nama_lengkap',
            responseData['user']['nama_lengkap'] ?? 'Tanpa Nama',
          );
          await prefs.setString('email', responseData['user']['email']);
          await prefs.setString(
            'no_handphone',
            responseData['user']['no_handphone'] ?? 'Belum Ditambahkan',
          );
          await prefs.setString(
            'jenis_kelamin',
            responseData['user']['jenis_kelamin'] ?? 'Belum Diatur',
          );
          await prefs.setString(
            'foto_profile',
            responseData['user']['foto_profile'] ??
                'assets/images/icon/profile.png',
          );
          await prefs.setString(
            'id_pegawai',
            responseData['user']['id_pegawai'] ?? '0000000000',
          );
          await prefs.setString(
            'jabatan',
            responseData['user']['jabatan'] ?? 'Belum Ada Jabatan',
          );
          await prefs.setString(
            'asal_upt',
            responseData['user']['asal_upt'] ?? '',
          );

          if (!mounted) return;
          AwesomeDialog(
            context: context,
            dialogType: DialogType.success,
            animType: AnimType.bottomSlide,
            dismissOnTouchOutside: false,
            dismissOnBackKeyPress: false,
            title: 'Berhasil Masuk',
            titleTextStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            desc: 'Selamat Datang 👋',
            btnOkText: 'Lanjutkan',
            btnOkColor: blueAccent,
            btnOkOnPress: () {
              Widget targetScreen = const UserDashboardScreen();
              String userRole = responseData['user']['role'];

              if (userRole == 'super_admin')
                targetScreen = const DashboardSuperAdminScreen();
              else if (userRole == 'admin')
                targetScreen = const AdminDashboardScreen();
              else if (userRole == 'kepala_upt')
                targetScreen = const DashboardKepalaUPTScreen();
              else if (userRole == 'petugas')
                targetScreen = const PetugasDashboardScreen();

              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      targetScreen,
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
            title: 'Gagal Login',
            titleTextStyle: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            desc: responseData['message'] ?? 'Email atau Password salah!',
            btnOkOnPress: () {},
            btnOkColor: Colors.red,
          ).show();
        }
      } catch (e) {
        debugPrint("❌ ERROR ASLI: $e");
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
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(),
            child: TextFormField(
              controller: emailController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.emailAddress,
              cursorColor: whiteColor,
              style: text14WhiteBold,
              decoration: InputDecoration(
                labelText: 'Masukkan Email',
                labelStyle: text14WhiteBold.copyWith(color: Colors.white70),
                prefixIcon: const Icon(
                  Icons.mail_rounded,
                  size: 24,
                  color: whiteColor,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: goldColor, width: 2),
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
          const SizedBox(height: 10),
          Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(),
            child: TextFormField(
              controller: passwordController,
              obscureText: _obscureText,
              textInputAction: TextInputAction.done,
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
                    _obscureText ? Icons.visibility_off : Icons.visibility,
                    color: whiteColor,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: whiteColor, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: goldColor, width: 2),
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
          const SizedBox(height: 20),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            child: SizedBox(
              height: 45,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => prosesLogin(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "MASUK",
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
            margin: const EdgeInsets.symmetric(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Belum memiliki akun? ", style: text13WhiteBold),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            const RegisterScreen(),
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
                    "Daftar Disini",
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
