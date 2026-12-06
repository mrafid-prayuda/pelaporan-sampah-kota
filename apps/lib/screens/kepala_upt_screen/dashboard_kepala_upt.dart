import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/kepala_upt_screen/tugas/daftar_tugas_kupt.dart';
import 'package:apps/screens/kepala_upt_screen/upt/upt_kepala_upt_screen.dart';
import 'package:apps/screens/kepala_upt_screen/laporan/kupt_daftar_laporan.dart';
import 'package:apps/screens/kepala_upt_screen/profile_screen/kepala_upt_profile_screen.dart';

class DashboardKepalaUPTScreen extends StatefulWidget {
  const DashboardKepalaUPTScreen({super.key});
  static String routeName = '/dashboard-kepala-upt';

  @override
  State<DashboardKepalaUPTScreen> createState() =>
      _DashboardKepalaUPTScreenState();
}

class _DashboardKepalaUPTScreenState extends State<DashboardKepalaUPTScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    KUPTDaftarLaporanScreen(),
    DaftarTugasKuptScreen(),
    UPTKepalaUPTScreen(),
    KepalaUPTProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: primaryColor,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: _buildCustomBottomNav(),
    );
  }

  Widget _buildCustomBottomNav() {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.only(top: 15),
      child: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 25),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: silverColor,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / 4;
              return SizedBox(
                height: 55,
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutBack,
                      left: itemWidth * _selectedIndex,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: itemWidth,
                        alignment: Alignment.center,
                        child: Container(
                          width: 60,
                          height: 80,
                          decoration: BoxDecoration(
                            color: cyanColor.withOpacity(0.15),
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildNavItem(Icons.assignment_rounded, 'Laporan', 0),
                        _buildNavItem(Icons.article_rounded, 'Tugas', 1),
                        _buildNavItem(Icons.dataset_rounded, 'UPT', 2),
                        _buildNavItem(Icons.account_box_rounded, 'Profile', 3),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isActive ? cyanColor : falseColor, size: 26),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isActive ? cyanColor : falseColor,
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w900 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
