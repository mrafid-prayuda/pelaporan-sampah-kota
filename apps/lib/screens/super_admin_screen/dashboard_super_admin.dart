import 'package:flutter/material.dart';
import 'package:apps/components/colors.dart';
import 'package:apps/screens/super_admin_screen/buat_akun_screen/buat_akun_screen.dart';
import 'package:apps/screens/super_admin_screen/daftar_akun_screen/daftar_akun_pegawai_screen.dart';
import 'package:apps/screens/super_admin_screen/folder_upt_screen/folder_upt_screen.dart';
import 'package:apps/screens/super_admin_screen/profile_screen/super_admin_profile_screen.dart';

class DashboardSuperAdminScreen extends StatefulWidget {
  final int initialIndex;
  const DashboardSuperAdminScreen({super.key, this.initialIndex = 0});
  static String routeName = '/dashboard-super-admin';

  @override
  State<DashboardSuperAdminScreen> createState() =>
      _DashboardSuperAdminScreenState();
}

class _DashboardSuperAdminScreenState extends State<DashboardSuperAdminScreen> {
  late int _selectedIndex;

  final List<Widget> _screens = const [
    DaftarAkunPegawaiScreen(),
    BuatAkunPegawaiScreen(),
    FolderDaftarUPTScreen(),
    SuperAdminProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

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
                        _buildNavItem(Icons.assignment_rounded, 'Akun', 0),
                        _buildNavItem(Icons.assignment_add, 'Buat Akun', 1),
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
