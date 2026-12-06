import 'package:apps/components/colors.dart';
import 'package:flutter/material.dart';
import 'package:apps/components/headers_app.dart' show HeadersApp;
import 'package:apps/screens/super_admin_screen/folder_upt_screen/components/component_folder_upt.dart'
    show ComponentFolderUpt;

class BodyFolderDaftarUPT extends StatefulWidget {
  const BodyFolderDaftarUPT({super.key});

  @override
  State<BodyFolderDaftarUPT> createState() => _BodyFolderDaftarUPTState();
}

class _BodyFolderDaftarUPTState extends State<BodyFolderDaftarUPT> {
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
            child: const HeadersApp(),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(top: 20, left: 15),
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
          const Expanded(child: ComponentFolderUpt()),
        ],
      ),
    );
  }
}
