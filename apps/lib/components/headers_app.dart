import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';

class HeadersApp extends StatefulWidget {
  const HeadersApp({super.key});

  @override
  State<HeadersApp> createState() => _HeadersAppState();
}

class _HeadersAppState extends State<HeadersApp> {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.only(top: 15),
      child: Row(
        children: [
          Image.asset('assets/images/Logo/White Logo.png', height: 45),
          const SizedBox(width: 10),
          const Text("Lapor Bersih", style: text14WhiteBold),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.info_outline_rounded,
              color: cyanAccent,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
