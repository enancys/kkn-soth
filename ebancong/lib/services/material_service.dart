import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/material_model.dart';
import 'dart:math';

class MaterialService {
  final String baseUrl = "https://soth-ebancong.my.id/api/materials";

  Future<MaterialModel?> getRandomMaterial() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List materials = data['data'];

      if (materials.isEmpty) return null;

      final randomIndex = Random().nextInt(materials.length);
      return MaterialModel.fromJson(materials[randomIndex]);
    }
    return null;
  }
}
