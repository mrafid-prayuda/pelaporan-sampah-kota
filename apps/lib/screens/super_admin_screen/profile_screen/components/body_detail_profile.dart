import 'package:apps/components/text_format.dart';
import 'package:flutter/material.dart';
import 'package:apps/screens/super_admin_screen/profile_screen/components/component_detail_profile.dart'
    show ComponentDetailProfileSuperAdmin;

class BodyDetailProfileSuperAdmin extends StatefulWidget {
  const BodyDetailProfileSuperAdmin({super.key});

  @override
  State<BodyDetailProfileSuperAdmin> createState() =>
      _BodyDetailProfileSuperAdminState();
}

class _BodyDetailProfileSuperAdminState
    extends State<BodyDetailProfileSuperAdmin> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_circle_left_outlined,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              Container(
                margin: const EdgeInsets.only(top: 12, left: 5),
                child: const Text('Detail Profile Saya', style: text16WhiteBold),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.transparent, width: 2),
          ),
          child: const CircleAvatar(
            radius: 55,
            backgroundColor: Color(0xFFCBE4F9),
            backgroundImage: AssetImage('assets/images/icon/profile.png'),
          ),
        ),
        const SizedBox(height: 20),
        const Expanded(child: ComponentDetailProfileSuperAdmin()),
      ],
    );
  }
}
