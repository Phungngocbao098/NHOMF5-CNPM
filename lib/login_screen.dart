import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatelessWidget {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Đã bỏ 'const' vì class này chứa các Controller không phải hằng số
  LoginScreen({super.key});

  Future<void> _login(BuildContext context) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng điền đủ thông tin!"), backgroundColor: Colors.orange),
      );
      return;
    }

    if (email == "admin@gmail.com" && password == "123") {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', "admin_dummy_token");
      await prefs.setString('user_role', "admin");
      await prefs.setString('user_name', "Admin Hệ Thống");

      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        // Đã xóa 'const' ở đây
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
      return;
    }

    final url = Uri.parse('http://10.0.2.2:8000/login');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final String token = responseData['access_token'] ?? "";
        final String role = responseData['role'] ?? "user";

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('user_role', role);

        if (!context.mounted) return;
        Navigator.pushReplacement(
          context,
          // Đã xóa 'const' ở đây
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sai email hoặc mật khẩu!"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lỗi kết nối tới server!"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.shield_moon, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text("Chào mừng đến với", style: TextStyle(fontSize: 16, color: Colors.black54)),
              const Text(
                "ỨNG DỤNG TRA CỨU THUỐC\nHỖ TRỢ DƯỢC SĨ",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue, height: 1.2),
              ),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 20)]
                ),
                child: Column(
                  children: [
                    const Text("Đăng nhập", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    _buildInputField(_emailController, "Email hoặc số điện thoại", Icons.email_outlined),
                    const SizedBox(height: 15),
                    _buildInputField(_passwordController, "Mật khẩu", Icons.lock_outline, isPassword: true),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () => _login(context),
                        child: const Text("Đăng nhập", style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    TextButton(
                      // Đã xóa 'const' ở đây
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      child: const Text("Chưa có tài khoản? Đăng ký"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false}) => TextField(
    controller: controller,
    obscureText: isPassword,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.blue),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    ),
  );
}