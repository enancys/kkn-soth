import 'package:flutter/material.dart';
import '../models/ParentModel.dart';
import '../services/api_service.dart';
import '../widgets/parent_card.dart';
import '../widgets/app_header.dart';

class ParentsPage extends StatefulWidget {
  const ParentsPage({super.key});

  @override
  State<ParentsPage> createState() => _ParentsPageState();
}

class _ParentsPageState extends State<ParentsPage> {
  late Future<List<ParentModel>> _parents;

  @override
  void initState() {
    super.initState();
    _parents = ApiService().getParents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Daftar Orang Tua'),
      body: FutureBuilder<List<ParentModel>>(
        future: _parents,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada data orang tua'));
          }

          final parents = snapshot.data!;
          return ListView.builder(
            itemCount: parents.length,
            itemBuilder: (context, index) {
              final parent = parents[index];
              return ParentCard(
                parent: parent,
                onSettingsTap: () {
                  // TODO: navigasi ke halaman edit / detail parent
                  print('Settings tapped for ${parent.parentName}');
                },
              );
            },
          );
        },
      ),
    );
  }
}
