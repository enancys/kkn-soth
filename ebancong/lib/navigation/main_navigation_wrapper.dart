import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/custom_bottom_navbar.dart';
import '../screens/home_page.dart';
import '../widgets/news_page.dart';
import '../widgets/event_page.dart';
import '../screens/settings_page.dart';

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const NewsPage(),
    const SizedBox(), // Placeholder untuk FAB
    EventPage(),
    const SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      // AppBar tanpa title
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        // Hapus title property
        // Tidak perlu centerTitle karena tidak ada title
      ),

      body: _pages[_currentIndex],

      bottomNavigationBar: CustomNavBarWithFAB(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
