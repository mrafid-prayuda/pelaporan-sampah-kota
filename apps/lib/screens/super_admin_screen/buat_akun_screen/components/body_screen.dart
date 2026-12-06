import 'package:flutter/material.dart';
import 'package:apps/components/headers_app.dart' show HeadersApp;
import 'package:apps/screens/super_admin_screen/buat_akun_screen/components/component_form_buat_akun.dart'
    show ComponentFormBuatAkunPegawai;

class BodyBuatAkunPegawai extends StatefulWidget {
  const BodyBuatAkunPegawai({super.key});

  @override
  State<BodyBuatAkunPegawai> createState() => _BodyBuatAkunPegawaiState();
}

class _BodyBuatAkunPegawaiState extends State<BodyBuatAkunPegawai> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const SizedBox(height: 30),
          Container(
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            child: HeadersApp(),
          ),
          const SizedBox(height: 10),
          Container(child: ComponentFormBuatAkunPegawai()),
        ],
      ),
    );
  }
}