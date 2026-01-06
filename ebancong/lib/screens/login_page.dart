import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Register Controllers - Updated for Parent
  final TextEditingController registerNameController = TextEditingController();
  final TextEditingController registerGreetingNameController =
      TextEditingController();
  final TextEditingController registerEmailController = TextEditingController();
  final TextEditingController registerPhoneController = TextEditingController();
  final TextEditingController registerAddressController =
      TextEditingController();
  final TextEditingController registerPasswordController =
      TextEditingController();
  final TextEditingController registerConfirmPasswordController =
      TextEditingController();

  bool isLoading = false;
  bool _obscurePassword = true;
  bool _obscureRegisterPassword = true;
  bool _obscureConfirmPassword = true;

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  // Form state
  bool _showRegisterForm = false;

  @override
  void initState() {
    super.initState();

    // Setup animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    registerNameController.dispose();
    registerGreetingNameController.dispose();
    registerEmailController.dispose();
    registerPhoneController.dispose();
    registerAddressController.dispose();
    registerPasswordController.dispose();
    registerConfirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> loginUser() async {
    if (!_validateLoginForm()) return;

    setState(() => isLoading = true);

    final url = Uri.parse("https://soth-ebancong.my.id/api/login");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "ngrok-skip-browser-warning": "true",
        },
        body: jsonEncode({
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
        }),
      );

      print("LOGIN STATUS: ${response.statusCode}");
      print("LOGIN BODY: ${response.body}");

      final data = jsonDecode(response.body);
      final childrenData = data['data']['children'];
      if (childrenData != null &&
          childrenData is List &&
          childrenData.isNotEmpty) {
        final firstChildId = childrenData[0]['id'];
        // Simpan childId ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('child_id', firstChildId);
        print('✅ Saved child_id: $firstChildId');
      } else {
        print('⚠️ No children found for this parent.');
      }

      if (response.statusCode == 200 && data["success"] == true) {
        final user = data["data"]["user"];
        final token = data["data"]["token"];

        final prefs = await SharedPreferences.getInstance();
        // Simpan data login ke SharedPreferences
        await _saveLoginData(token, user);
        final parentId = user['parent_id'] ?? prefs.getInt('parent_id');
        await _fetchAndSaveChildId(parentId!, token);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Login berhasil!"),
            backgroundColor: Colors.green.shade500,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        // Arahkan ke HomePage
        Navigator.pushReplacementNamed(context, "/main");
      } else {
        // Handle error response
        String errorMessage = data["message"] ?? "Login gagal";
        if (data["errors"] != null) {
          // Jika ada error validasi
          final errors = data["errors"];
          if (errors is Map) {
            errorMessage =
                errors.values.first?.first?.toString() ?? errorMessage;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red.shade500,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      _handleNetworkError(e);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> registerUser() async {
    if (!_validateRegisterForm()) return;

    setState(() => isLoading = true);

    final url = Uri.parse("https://soth-ebancong.my.id/api/register");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "ngrok-skip-browser-warning": "true",
        },
        body: jsonEncode({
          "name": registerNameController.text.trim(),
          "greeting_name": registerGreetingNameController.text.trim(),
          "email": registerEmailController.text.trim(),
          "phone": registerPhoneController.text.trim(),
          "address": registerAddressController.text.trim(),
          "password": registerPasswordController.text.trim(),
          "password_confirmation": registerConfirmPasswordController.text
              .trim(),
        }),
      );

      print("REGISTER STATUS: ${response.statusCode}");
      print("REGISTER BODY: ${response.body}");

      // Handle different response status codes
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Registrasi berhasil! Silakan login."),
              backgroundColor: Colors.green.shade500,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );

          // Switch back to login form
          _toggleForm();

          // Clear register form
          _clearRegisterForm();
        } else {
          _handleApiError(data);
        }
      } else if (response.statusCode == 422) {
        // Validation errors
        final data = jsonDecode(response.body);
        _handleValidationErrors(data);
      } else if (response.statusCode == 404) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              "Endpoint register tidak ditemukan. Periksa konfigurasi server.",
            ),
            backgroundColor: Colors.orange.shade500,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Terjadi kesalahan: ${response.statusCode}"),
            backgroundColor: Colors.red.shade500,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      _handleNetworkError(e);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _clearRegisterForm() {
    registerNameController.clear();
    registerGreetingNameController.clear();
    registerEmailController.clear();
    registerPhoneController.clear();
    registerAddressController.clear();
    registerPasswordController.clear();
    registerConfirmPasswordController.clear();
  }

  void _handleApiError(Map<String, dynamic> data) {
    String errorMessage = data["message"] ?? "Registrasi gagal";
    if (data["errors"] != null) {
      final errors = data["errors"];
      if (errors is Map) {
        errorMessage = errors.values.first?.first?.toString() ?? errorMessage;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red.shade500,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleValidationErrors(Map<String, dynamic> data) {
    String errorMessage = "Validasi gagal";
    if (data["errors"] != null) {
      final errors = data["errors"];
      if (errors is Map) {
        // Ambil error pertama
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          errorMessage = firstError.first;
        }
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.orange.shade500,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleNetworkError(dynamic e) {
    String errorMessage = "Terjadi kesalahan jaringan";

    if (e is http.ClientException) {
      errorMessage =
          "Tidak dapat terhubung ke server. Periksa koneksi internet Anda.";
    } else if (e is FormatException) {
      errorMessage = "Response dari server tidak valid.";
    } else {
      errorMessage = "Error: $e";
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red.shade500,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  bool _validateLoginForm() {
    if (emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Email harus diisi"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    if (passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Password harus diisi"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    return true;
  }

  bool _validateRegisterForm() {
    if (registerNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Nama lengkap harus diisi"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    if (registerEmailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Email harus diisi"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    if (registerPhoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Nomor telepon harus diisi"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    if (registerPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Password harus diisi"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    if (registerPasswordController.text !=
        registerConfirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Konfirmasi password tidak sesuai"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    if (registerPasswordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Password minimal 6 karakter"),
          backgroundColor: Colors.orange.shade500,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }

    return true;
  }

  void _toggleForm() {
    setState(() {
      _showRegisterForm = !_showRegisterForm;
    });
  }

  // Method untuk menyimpan data login
  // Method untuk menyimpan data login - PERBAIKAN
  Future<void> _saveLoginData(String token, dynamic user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Print debug info
    print('💾 Saving login data...');
    print('   User data: $user');
    print('   User type: ${user.runtimeType}');

    // Save basic auth data
    await prefs.setString('token', token);
    await prefs.setString('user', jsonEncode(user));
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('loginTime', DateTime.now().toIso8601String());

    // Extract and save user_id
    if (user['id'] != null) {
      final userId = user['id'];
      await prefs.setInt(
        'user_id',
        userId is int ? userId : int.parse(userId.toString()),
      );
      print('✅ Saved user_id: $userId');
    }

    // Extract and save parent_id - INI YANG PENTING
    if (user['parent_id'] != null) {
      final parentId = user['parent_id'];
      await prefs.setInt(
        'parent_id',
        parentId is int ? parentId : int.parse(parentId.toString()),
      );
      print('✅ Saved parent_id: $parentId');
    } else if (user['parent'] != null && user['parent']['id'] != null) {
      // Jika formatnya nested parent object
      final parentId = user['parent']['id'];
      await prefs.setInt(
        'parent_id',
        parentId is int ? parentId : int.parse(parentId.toString()),
      );
      print('✅ Saved parent_id from nested object: $parentId');
    } else {
      // Jika tidak ada parent_id di response, coba ambil dari API
      print('⚠️ parent_id not found in login response, trying to fetch...');
      await _fetchAndSaveParentId(token, user['id']);
    }

    // Save other user info for debugging
    if (user['name'] != null) {
      await prefs.setString('user_name', user['name'].toString());
    }
    if (user['email'] != null) {
      await prefs.setString('user_email', user['email'].toString());
    }

    // Print confirmation
    print('🎉 Login data saved successfully');
    print('   token saved: ${prefs.getString('token') != null}');
    print('   parent_id saved: ${prefs.getInt('parent_id')}');
    print('   user_id saved: ${prefs.getInt('user_id')}');
  }

  Future<void> _fetchAndSaveChildId(int parentId, String token) async {
    final url = Uri.parse(
      "https://soth-ebancong.my.id/api/childrens?parent_id=$parentId",
    );
    try {
      final response = await http.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null &&
            data['data'] is List &&
            data['data'].isNotEmpty) {
          final firstChild = data['data'][0]; // ambil anak pertama
          final childId = firstChild['id'];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('child_id', childId);
          print('✅ Saved child_id: $childId');
        }
      }
    } catch (e) {
      print('❌ Failed to fetch child_id: $e');
    }
  }

  // Method untuk fetch parent_id dari API jika tidak ada di response login
  Future<void> _fetchAndSaveParentId(String token, dynamic userId) async {
    try {
      print('🔄 Fetching parent data from API...');

      // Coba endpoint-endpoint yang mungkin
      final endpoints = [
        'https://soth-ebancong.my.id/api/parent/me',
        'https://soth-ebancong.my.id/api/parent',
        'https://soth-ebancong.my.id/api/user/parent',
        'https://soth-ebancong.my.id/api/parents/$userId',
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

          print('   Trying endpoint: $endpoint');
          print('   Status: ${response.statusCode}');

          if (response.statusCode == 200) {
            final Map<String, dynamic> data = json.decode(response.body);
            print('   Response: $data');

            // Cari parent_id dalam berbagai format
            if (data['data'] != null && data['data'] is Map) {
              final parentData = data['data'];
              if (parentData['id'] != null) {
                final parentId = parentData['id'];
                await _saveParentId(parentId);
                return;
              }
            } else if (data['parent'] != null && data['parent'] is Map) {
              final parentData = data['parent'];
              if (parentData['id'] != null) {
                final parentId = parentData['id'];
                await _saveParentId(parentId);
                return;
              }
            } else if (data['id'] != null) {
              // Jika response langsung adalah parent data
              final parentId = data['id'];
              await _saveParentId(parentId);
              return;
            }
          }
        } catch (e) {
          print('   Endpoint failed: $e');
        }
      }

      print('❌ Could not fetch parent_id from any endpoint');
    } catch (e) {
      print('❌ Error fetching parent_id: $e');
    }
  }

  // Helper method untuk menyimpan parent_id
  Future<void> _saveParentId(dynamic parentId) async {
    final prefs = await SharedPreferences.getInstance();
    final id = parentId is int ? parentId : int.parse(parentId.toString());
    await prefs.setInt('parent_id', id);
    print('✅ Successfully fetched and saved parent_id: $id');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.scale(scale: _scaleAnimation.value, child: child),
          );
        },
        child: Stack(
          children: [
            // Background Gradient
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue.shade50, Colors.white, Colors.white],
                ),
              ),
            ),

            // Content
            SingleChildScrollView(
              padding: const EdgeInsets.all(25.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),

                  // Logo/Icon App dengan animasi
                  SlideTransition(
                    position: _slideAnimation,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.blue.shade500,
                            Colors.purple.shade500,
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.shade300.withOpacity(0.4),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.family_restroom_rounded,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Title dengan animasi
                  SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        Text(
                          _showRegisterForm ? "DAFTAR ORANG TUA" : "MASUK",
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _showRegisterForm
                              ? "Buat akun untuk memantau perkembangan anak"
                              : "Selamat datang di Aplikasi KKN",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Form Container dengan animasi
                  SlideTransition(
                    position: _slideAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.grey.shade100,
                          width: 1,
                        ),
                      ),
                      child: _showRegisterForm
                          ? _buildRegisterForm()
                          : _buildLoginForm(),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Toggle Form Button
                  SlideTransition(
                    position: _slideAnimation,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _showRegisterForm
                              ? "Sudah punya akun?"
                              : "Belum punya akun?",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _toggleForm,
                          child: Text(
                            _showRegisterForm
                                ? "Masuk di sini"
                                : "Daftar sebagai Orang Tua",
                            style: TextStyle(
                              color: Colors.blue.shade600,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        // Email Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: emailController,
            decoration: InputDecoration(
              labelText: "Email",
              hintText: "Masukkan email Anda",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.email_rounded, color: Colors.blue.shade600),
              ),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
        ),

        const SizedBox(height: 20),

        // Password Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: "Password",
              hintText: "Masukkan password Anda",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.lock_rounded, color: Colors.blue.shade600),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: Colors.grey.shade500,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Forgot Password
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    "Fitur lupa password sedang dalam pengembangan",
                  ),
                  backgroundColor: Colors.orange.shade500,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(
              "Lupa Password?",
              style: TextStyle(
                color: Colors.blue.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Login Button
        isLoading
            ? Container(
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              )
            : Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.shade400.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: loginUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "MASUK",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      children: [
        // Nama Lengkap Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerNameController,
            decoration: InputDecoration(
              labelText: "Nama Lengkap",
              hintText: "Masukkan nama lengkap Anda",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.person_rounded, color: Colors.blue.shade600),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Nama Panggilan Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerGreetingNameController,
            decoration: InputDecoration(
              labelText: "Nama Panggilan (Opsional)",
              hintText: "Contoh: Bunda, Ayah, Mama, Papa",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.face_rounded, color: Colors.blue.shade600),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Email Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerEmailController,
            decoration: InputDecoration(
              labelText: "Email",
              hintText: "Masukkan email aktif Anda",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.email_rounded, color: Colors.blue.shade600),
              ),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
        ),

        const SizedBox(height: 16),

        // Phone Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerPhoneController,
            decoration: InputDecoration(
              labelText: "Nomor Telepon",
              hintText: "Masukkan nomor telepon aktif",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.phone_rounded, color: Colors.blue.shade600),
              ),
            ),
            keyboardType: TextInputType.phone,
          ),
        ),

        const SizedBox(height: 16),

        // Address Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerAddressController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: "Alamat (Opsional)",
              hintText: "Masukkan alamat tempat tinggal",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.home_rounded, color: Colors.blue.shade600),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Password Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerPasswordController,
            obscureText: _obscureRegisterPassword,
            decoration: InputDecoration(
              labelText: "Password",
              hintText: "Buat password (min. 6 karakter)",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(Icons.lock_rounded, color: Colors.blue.shade600),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureRegisterPassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: Colors.grey.shade500,
                ),
                onPressed: () {
                  setState(() {
                    _obscureRegisterPassword = !_obscureRegisterPassword;
                  });
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Confirm Password Field
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: registerConfirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: "Konfirmasi Password",
              hintText: "Masukkan kembali password Anda",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                child: Icon(
                  Icons.lock_reset_rounded,
                  color: Colors.blue.shade600,
                ),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: Colors.grey.shade500,
                ),
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Info Text
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade100),
          ),
          child: Row(
            children: [
              Icon(Icons.info_rounded, color: Colors.blue.shade600, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Akun ini khusus untuk orang tua/wali murid. Setelah registrasi, Anda dapat menambahkan data anak.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Register Button
        isLoading
            ? Container(
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.green.shade600,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              )
            : Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.shade400.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "DAFTAR SEBAGAI ORANG TUA",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}
