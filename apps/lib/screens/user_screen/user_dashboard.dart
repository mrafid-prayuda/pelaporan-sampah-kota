import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/user_screen/beranda_screen/user_beranda.dart';
import 'package:apps/screens/user_screen/buat_laporan_screen/user_add_laporan.dart';
import 'package:apps/screens/user_screen/status_laporan_screen/user_status_laporan.dart';
import 'package:apps/screens/user_screen/profile_screen/user_profile_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  final int initialIndex; // <--- Penangkap pesanan Tab
  const UserDashboardScreen({
    super.key,
    this.initialIndex = 0,
  }); // <--- Default Tab 0 (Beranda)
  static String routeName = '/dashboard-user';

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  late int
  _selectedIndex; // <--- Pakai late karena nunggu data dari lemparan layar

  @override
  void initState() {
    super.initState();
    // Set index awal sesuai pesanan dari lemparan halaman sebelumnya
    _selectedIndex = widget.initialIndex;
  }

  final List<Widget> _screens = const [
    UserBerandaScreen(),
    UserAddLaporanScreen(),
    UserRiwayatLaporanScreen(),
    UserProfileScreen(),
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
      color: primaryColor,
      padding: const EdgeInsets.only(top: 15),
      child: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 15),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: silverColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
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
                          width: 80,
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
                        _buildNavItem(Icons.dashboard_rounded, 'Beranda', 0),
                        _buildNavItem(Icons.assignment_add, 'Laporan', 1),
                        _buildNavItem(Icons.assignment_rounded, 'Riwayat', 2),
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
            Icon(
              icon,
              color: isActive
                  ? const Color.fromARGB(255, 6, 146, 146)
                  : falseColor,
              size: 30,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isActive
                        ? const Color.fromARGB(255, 6, 146, 146)
                        : falseColor,
                    fontSize: isActive ? 12 : 12,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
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
