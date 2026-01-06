import 'package:flutter/material.dart';
import '../widgets/app_header.dart';
import '../widgets/parent_section.dart';
import '../widgets/hero_section.dart';
import '../widgets/ChildrenSection.dart';
import '../widgets/menu_section.dart';
import '../widgets/material_recommendation_section.dart';
import '../widgets/upcoming_event_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: "Dashboard KKN"),

      // ❗ HANYA SATU SingleChildScrollView
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(), // 👈 Smooth scroll
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ParentSection(),
              const HeroSection(),
              const ChildrenSection(),
              const MenuSection(),
              const MaterialRecommendationSection(),
              const UpcomingEventSection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget DashboardCard
class DashboardCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 40, color: Colors.blueAccent),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
