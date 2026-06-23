import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart'; // Đảm bảo file này tồn tại trong lib/
import 'login_screen.dart'; // Đảm bảo file này tồn tại trong lib/

void main() async {
  // Đảm bảo các bindings của Flutter đã được khởi tạo trước khi gọi SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();

  // Kiểm tra trạng thái đăng nhập từ bộ nhớ thiết bị
  final prefs = await SharedPreferences.getInstance();
  final String? token = prefs.getString('auth_token');

  // Logic: Nếu token tồn tại và có dữ liệu thì đã đăng nhập
  final bool isLoggedIn = token != null && token.isNotEmpty;

  runApp(PharmaApp(isLoggedIn: isLoggedIn));
}

class PharmaApp extends StatelessWidget {
  final bool isLoggedIn;

  const PharmaApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pharma Lookup',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Điều hướng người dùng dựa trên trạng thái đăng nhập
      // HomeScreen() và LoginScreen() không để const vì chúng có thể được khởi tạo mới
      home: isLoggedIn ? const HomeScreen() : LoginScreen(),
    );
  }
}