import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/headers_app.dart';
import 'package:apps/screens/admin_screen/daftar_upt/components/component_folder_upt_admin.dart';

class DaftarUPTAdminBody extends StatefulWidget {
  const DaftarUPTAdminBody({super.key});

  @override
  State<DaftarUPTAdminBody> createState() => _DaftarUPTAdminBodyState();
}

class _DaftarUPTAdminBodyState extends State<DaftarUPTAdminBody> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 35),
        Container(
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
                "Daftar Folder UPT",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: whiteColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(),
            child: const ComponentFolderUptAdmin(),
          ),
        ),
        
      ],
    );
  }
}