import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/growth_records_page.dart'; // pastikan path ini benar

class GrowthRecordsPageWrapper extends StatelessWidget {
  const GrowthRecordsPageWrapper({super.key});

  Future<int> _getChildId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('child_id') ?? 1; // fallback kalau kosong
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _getChildId(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return GrowthRecordsPage(childId: snapshot.data!);
      },
    );
  }
}
