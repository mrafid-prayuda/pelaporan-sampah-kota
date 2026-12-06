import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/components/text_format.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/pilih_kepala_upt.dart';

class BodySetupUpt extends StatefulWidget {
  const BodySetupUpt({super.key});

  @override
  State<BodySetupUpt> createState() => _BodySetupUptState();
}

class _BodySetupUptState extends State<BodySetupUpt> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController namaUptController = TextEditingController();
  TextEditingController alamatUptController = TextEditingController();

  void lanjutkanPilihKepala() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushNamed(
        context,
        PilihKepalaUptScreen.routeName,
        arguments: {
          'nama_upt': namaUptController.text,
          'alamat_upt': alamatUptController.text,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 15, right: 15),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_circle_left_outlined,
                    color: whiteColor,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 15),
                Text(
                  "Tambah Daftar UPT",
                  style: text16WhiteBold.copyWith(fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          // GANTI EXPANDED MENJADI FLEXIBLE DI SINI
          Flexible(
            child: Container(
              // Pakai margin bottom agar saat keyboard hilang, kotaknya nggak terlalu mepet ke bawah
              margin: const EdgeInsets.only(left: 15, right: 15, bottom: 20),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 1.5),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    // TAMBAHKAN INI: Memastikan kolom hanya mengambil ruang seukuran isinya saja
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          "Form Tambah Daftar UPT",
                          style: text12WhiteBold.copyWith(fontSize: 15),
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Divider(color: whiteColor, thickness: 1),
                      const SizedBox(height: 5),
                      const Text("Nama UPT", style: text12WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: namaUptController,
                        cursorColor: whiteColor,
                        style: text14WhiteBold,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Nama UPT...',
                          hintStyle: text14WhiteBold.copyWith(
                            color: Colors.white54,
                          ),
                          prefixIcon: const Icon(
                            Icons.article_rounded,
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
                        validator: (value) => value!.isEmpty
                            ? 'Nama UPT tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 15),
                      const Text("Alamat UPT", style: text12WhiteBold),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: alamatUptController,
                        cursorColor: whiteColor,
                        style: text14WhiteBold,
                        maxLines: 3,
                        minLines: 1,
                        decoration: InputDecoration(
                          hintText: 'Masukkan Alamat UPT...',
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
                        textInputAction: TextInputAction.done,
                        validator: (value) => value!.isEmpty
                            ? 'Alamat UPT tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 15),
                      const Divider(color: whiteColor, thickness: 1),
                      const SizedBox(height: 10),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        child: SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: lanjutkanPilihKepala,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF007B7B),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: const Text(
                              "Pilih Kepala UPT",
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
