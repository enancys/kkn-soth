import 'package:flutter/material.dart';
import '../models/ParentModel.dart';

class ParentCard extends StatelessWidget {
  final ParentModel parent;
  final VoidCallback onSettingsTap;

  const ParentCard({
    super.key,
    required this.parent,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: parent.profilePicture.isNotEmpty
              ? NetworkImage(parent.profilePicture)
              : const AssetImage('assets/images/default_profile.png')
                    as ImageProvider,
        ),
        title: Text(
          parent.parentName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(parent.userRole),
        trailing: IconButton(
          icon: const Icon(Icons.settings),
          onPressed: onSettingsTap,
        ),
      ),
    );
  }
}
