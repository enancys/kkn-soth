import 'package:ebancong/services/growth_records_wrapper.dart';
import 'package:ebancong/widgets/news_detail_page.dart';
import 'package:ebancong/widgets/news_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/login_page.dart';
import 'screens/splash_screen.dart';
import 'navigation/main_navigation_wrapper.dart';
import 'widgets/add_child_page.dart';

import './screens/growth_records_page.dart';
import 'package:shared_preferences/shared_preferences.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⬅ Inisialisasi locale tanggal
  await initializeDateFormatting('id_ID', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      title: 'Aplikasi SOTH KKN',

      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Inter',
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
        ),
      ),

      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/main': (context) => const MainNavigationWrapper(),
        '/add-child': (context) => const AddChildPage(),
        '/pertumbuhan': (context) => const GrowthRecordsPageWrapper(),
        '/news_detail': (context) => const NewsDetailPage(),
        '/artikel': (context) => const NewsPage(),
        '/ruang_belajar': (context) => const NewsPage(),
        '/panduan_parenting': (context) => const NewsPage(),
        '/kesehatan': (context) => const NewsPage(),
        
        // '/pertumbuhan': (context) => FutureBuilder<int>(
        //   future: SharedPreferences.getInstance().then(
        //     (prefs) => prefs.getInt('child_id') ?? 1,
        //   ),
        //   builder: (context, snapshot) {
        //     if (snapshot.connectionState == ConnectionState.waiting) {
        //       return const Scaffold(
        //         body: Center(child: CircularProgressIndicator()),
        //       );
        //     } else if (snapshot.hasError) {
        //       return Scaffold(
        //         body: Center(child: Text('Error: ${snapshot.error}')),
        //       );
        //     } else {
        //       final childId = snapshot.data!;
        //       return GrowthRecordsPage(childId: childId);
        //     }
        //   },
        // ),
      },
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title, style: const TextStyle(fontSize: 24))),
    );
  }
}
