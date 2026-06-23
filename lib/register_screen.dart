import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // Đã thêm import này

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _licenseController = TextEditingController();
  final _workplaceController = TextEditingController();

  Future<void> _register() async {
    if (_passController.text != _confirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mật khẩu không khớp!"), backgroundColor: Colors.red));
      return;
    }

    final url = Uri.parse('http://10.0.2.2:8000/register');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "full_name": _nameController.text.trim(),
          "email": _emailController.text.trim(),
          "phone": _phoneController.text.trim(),
          "password": _passController.text.trim(),
          "license_number": _licenseController.text.trim(),
          "workplace": _workplaceController.text.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // --- THÊM: LƯU TÊN NGƯỜI DÙNG VÀO BỘ NHỚ ---
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_name', _nameController.text.trim());
        // ------------------------------------------

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đăng ký thành công!"), backgroundColor: Colors.green));
        Navigator.pop(context); // Quay lại màn hình đăng nhập
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: ${response.body}"), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Không thể kết nối Server!"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Đăng ký tài khoản", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0D1C2E))),
            const Text("Tạo tài khoản để trải nghiệm đầy đủ tính năng", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),

            _buildTextField(Icons.person_outline, "Họ và tên", _nameController),
            _buildTextField(Icons.email_outlined, "Email", _emailController),
            _buildTextField(Icons.phone_outlined, "Số điện thoại", _phoneController, keyboardType: TextInputType.phone),
            _buildTextField(Icons.lock_outline, "Mật khẩu", _passController, isPassword: true),
            _buildTextField(Icons.lock_outline, "Xác nhận mật khẩu", _confirmPassController, isPassword: true),
            _buildTextField(Icons.badge_outlined, "Số chứng chỉ hành nghề", _licenseController),
            _buildTextField(Icons.account_balance_outlined, "Nơi công tác", _workplaceController),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0066FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                onPressed: _register,
                child: const Text("Đăng ký", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(IconData icon, String label, TextEditingController controller, {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.blue),
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}