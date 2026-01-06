// widgets/custom_navbar_with_fab.dart
import 'package:flutter/material.dart';


class CustomNavBarWithFAB extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomNavBarWithFAB({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<CustomNavBarWithFAB> createState() => _CustomNavBarWithFABState();
}

class _CustomNavBarWithFABState extends State<CustomNavBarWithFAB> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Bottom Navigation Bar
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BottomNavigationBar(
              currentIndex: widget.currentIndex,
              onTap: widget.onTap,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: Colors.blue.shade600,
              unselectedItemColor: Colors.grey.shade500,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined, size: 24),
                  activeIcon: Icon(Icons.home_rounded, size: 24),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.article_outlined, size: 24),
                  activeIcon: Icon(Icons.article_rounded, size: 24),
                  label: 'Berita',
                ),
                // Item kosong untuk FAB
                BottomNavigationBarItem(
                  icon: Icon(Icons.circle_outlined, size: 0),
                  activeIcon: Icon(Icons.circle, size: 0),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.event_outlined, size: 24),
                  activeIcon: Icon(Icons.event_rounded, size: 24),
                  label: 'Kegiatan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined, size: 24),
                  activeIcon: Icon(Icons.settings_rounded, size: 24),
                  label: 'Pengaturan',
                ),
              ],
            ),
          ),
        ),

        // Floating Action Button di Tengah
        Positioned(
          left: MediaQuery.of(context).size.width / 2 - 30,
          bottom: 25,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue.shade600,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.shade300.withOpacity(0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.qr_code_scanner_rounded,
                color: Colors.white,
                size: 28,
              ),
              onPressed: () {
                // Action untuk scan QR atau fitur utama
                widget.onTap(2); // Navigate to kegiatan
              },
            ),
          ),
        ),
      ],
    );
  }
}
