import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart'; // Import AuthService
import '../services/parent_service.dart'; // Import ParentService jika ada

class AddChildPage extends StatefulWidget {
  const AddChildPage({super.key});

  @override
  State<AddChildPage> createState() => _AddChildPageState();
}

class _AddChildPageState extends State<AddChildPage> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final classController = TextEditingController();

  File? selectedImage;
  bool isLoading = false;
  bool isLoadingParent = false;
  int? parentId;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadParentId();
  }

  Future<void> _loadParentId() async {
    setState(() => isLoadingParent = true);

    try {
      print('🔍 Starting parent_id loading process...');

      // Method 1: Ambil dari AuthService
      parentId = await AuthService.getParentId();

      // Method 2: Jika masih null, coba fetch dari API
      if (parentId == null || parentId == 0) {
        print('🔄 parent_id not found, trying to fetch from API...');

        try {
          // Coba ambil data parent dari API
          final parentData = await _fetchParentData();
          if (parentData != null && parentData['id'] != null) {
            parentId = int.tryParse(parentData['id'].toString());

            if (parentId != null && parentId! > 0) {
              print('✅ Got parent_id from API: $parentId');
              await AuthService.saveParentId(parentId!);
            }
          }
        } catch (e) {
          print('❌ Error fetching parent data: $e');
        }
      }

      // Method 3: Cek SharedPreferences langsung (fallback)
      if (parentId == null || parentId == 0) {
        final prefs = await SharedPreferences.getInstance();
        parentId = prefs.getInt('parent_id');
        print('🔄 Checked SharedPreferences directly: $parentId');
      }

      // Set error message jika parent_id masih tidak ditemukan
      if (parentId == null || parentId == 0) {
        setState(() {
          errorMessage = '''
Parent ID tidak ditemukan. Kemungkinan penyebab:
1. Anda belum login sebagai orang tua
2. Data login tidak lengkap
3. Akun Anda tidak terdaftar sebagai orang tua

Silakan logout dan login kembali, atau hubungi admin.
''';
        });
      } else {
        print('🎉 Parent ID successfully loaded: $parentId');
      }
    } catch (e) {
      print('❌ Error in _loadParentId: $e');
      setState(() {
        errorMessage = 'Terjadi kesalahan saat memuat data: $e';
      });
    } finally {
      if (mounted) {
        setState(() => isLoadingParent = false);
      }
    }
  }

  Future<Map<String, dynamic>?> _fetchParentData() async {
    try {
      print('🌐 Fetching parent data from API...');

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        print('❌ No token found');
        return null;
      }

      // Coba endpoint yang mungkin mengembalikan parent data
      final endpoints = [
        'https://soth-ebancong.my.id/api/parent/me',
        'https://soth-ebancong.my.id/api/parent',
        'https://soth-ebancong.my.id/api/user/parent',
      ];

      for (var endpoint in endpoints) {
        try {
          final response = await http.get(
            Uri.parse(endpoint),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          );

          print('📡 Trying endpoint: $endpoint');
          print('   Status: ${response.statusCode}');

          if (response.statusCode == 200) {
            final Map<String, dynamic> data = json.decode(response.body);
            print('✅ Success response from $endpoint');

            // Cari parent data dalam berbagai format
            if (data['data'] != null && data['data'] is Map) {
              return data['data'];
            } else if (data['parent'] != null && data['parent'] is Map) {
              return data['parent'];
            } else if (data.containsKey('id')) {
              return data;
            }
          }
        } catch (e) {
          print('⚠️ Endpoint $endpoint failed: $e');
        }
      }

      return null;
    } catch (e) {
      print('❌ Error in _fetchParentData: $e');
      return null;
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> submitChild() async {
    // Validasi input
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Nama anak harus diisi")));
      return;
    }

    if (ageController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Umur harus diisi")));
      return;
    }

    // Validasi parent_id
    if (parentId == null || parentId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Parent ID tidak valid, silakan login ulang"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = await prefs.getString('token');

      if (token == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Token tidak ditemukan, silakan login ulang"),
          ),
        );
        setState(() => isLoading = false);
        return;
      }

      var request = http.MultipartRequest(
        "POST",
        Uri.parse("https://soth-ebancong.my.id/api/childrens"),
      );

      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });

      // DATA FORM - Pastikan format sesuai API
      request.fields['parent_id'] = parentId!.toString();
      request.fields['name'] = nameController.text.trim();
      request.fields['age'] = ageController.text.trim();
      request.fields['class'] = classController.text.trim();

      print('📤 Sending child data:');
      print('   parent_id: $parentId');
      print('   name: ${nameController.text}');
      print('   age: ${ageController.text}');
      print('   class: ${classController.text}');

      // UPLOAD FOTO
      if (selectedImage != null) {
        print('📷 Uploading photo: ${selectedImage!.path}');
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile_picture', // Pastikan key ini sesuai dengan API
            selectedImage!.path,
          ),
        );
      }

      // KIRIM REQUEST
      final res = await request.send();
      final resBody = await res.stream.bytesToString();

      print("📡 Response Status: ${res.statusCode}");
      print("📦 Response Body: $resBody");

      if (res.statusCode == 201 || res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Anak berhasil ditambahkan"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        String errorMessage = "Gagal menambah anak (${res.statusCode})";

        try {
          final json = jsonDecode(resBody);
          if (json['message'] != null) {
            errorMessage = json['message'].toString();
          } else if (json['errors'] != null) {
            // Format Laravel validation errors
            final errors = json['errors'];
            if (errors is Map) {
              errorMessage = "";
              errors.forEach((key, value) {
                if (value is List) {
                  errorMessage += "${value.join(', ')}\n";
                }
              });
            } else {
              errorMessage = errors.toString();
            }
          }
        } catch (e) {
          print('❌ Error parsing response: $e');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      print('❌ Network error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Network error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Anak"),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Loading state untuk parent_id
            if (isLoadingParent)
              Container(
                padding: const EdgeInsets.all(20),
                child: const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      "Memuat data orang tua...",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            // Error state jika parent_id tidak ditemukan
            else if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red.shade600),
                        const SizedBox(width: 10),
                        const Text(
                          "Perhatian",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      errorMessage!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: _loadParentId,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Coba Lagi"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text("Kembali"),
                    ),
                  ],
                ),
              )
            // Form input jika parent_id ditemukan
            else if (parentId != null && parentId! > 0)
              Column(
                children: [
                  // Header info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade600),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Parent ID: $parentId",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Data akan ditambahkan untuk akun orang tua ini",
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // FOTO PROFIL
                  Center(
                    child: Column(
                      children: [
                        InkWell(
                          onTap: pickImage,
                          borderRadius: BorderRadius.circular(60),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.blue.shade100,
                            backgroundImage: selectedImage != null
                                ? FileImage(selectedImage!)
                                : null,
                            child: selectedImage == null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt,
                                        size: 40,
                                        color: Colors.blue.shade600,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "Tambahkan Foto",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.blue.shade600,
                                        ),
                                      ),
                                    ],
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (selectedImage != null)
                          TextButton(
                            onPressed: pickImage,
                            child: const Text("Ganti Foto"),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // FORM INPUT
                  _buildTextField(
                    controller: nameController,
                    label: "Nama Anak *",
                    hint: "Masukkan nama lengkap anak",
                    icon: Icons.person,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: ageController,
                    label: "Umur *",
                    hint: "Contoh: 5",
                    icon: Icons.cake,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: classController,
                    label: "Kelas",
                    hint: "Contoh: TK A, SD 1, dll",
                    icon: Icons.school,
                  ),

                  const SizedBox(height: 32),

                  // SUBMIT BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton.icon(
                            onPressed: submitChild,
                            icon: const Icon(Icons.save),
                            label: const Text(
                              "Simpan Data Anak",
                              style: TextStyle(fontSize: 16),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                            ),
                          ),
                  ),
                ],
              )
            // Default loading
            else
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.blue.shade600),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          keyboardType: keyboardType,
        ),
      ],
    );
  }
}
