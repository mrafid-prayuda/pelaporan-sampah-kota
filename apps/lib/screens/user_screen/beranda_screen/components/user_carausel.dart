import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:apps/components/colors.dart';

class UserCarausel extends StatefulWidget {
  const UserCarausel({super.key});

  @override
  State<UserCarausel> createState() => _UserCarauselState();
}

class _UserCarauselState extends State<UserCarausel> {
  final CarouselSliderController _controller = CarouselSliderController();

  final List<String> imgList = [
    'assets/images/banner/Apa itu Lapor Bersih.png',
    'assets/images/banner/Definisi Lapor Bersih.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      decoration: BoxDecoration(
        color: silverColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _controller.previousPage(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "⋮",
                  style: TextStyle(
                    color: activeColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(
                  Icons.arrow_circle_left_outlined,
                  color: activeColor,
                  size: 24,
                ),
                const Text(
                  "⋮",
                  style: TextStyle(
                    color: activeColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: CarouselSlider(
              carouselController: _controller,
              options: CarouselOptions(
                height: 150,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                viewportFraction: 1.0,
              ),
              items: imgList
                  .map(
                    (item) => Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: Colors.grey.shade200,
                        image: DecorationImage(
                          image: AssetImage(item),
                          fit: BoxFit.cover,
                          onError: (exception, stackTrace) =>
                              print('Gambar banner gagal dimuat'),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(width: 3),
          GestureDetector(
            onTap: () => _controller.nextPage(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "⋮",
                  style: TextStyle(
                    color: activeColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(
                  Icons.arrow_circle_right_outlined,
                  color: activeColor,
                  size: 24,
                ),
                const Text(
                  "⋮",
                  style: TextStyle(
                    color: activeColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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
