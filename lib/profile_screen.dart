import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          Stack(
            children: [
              Container(height: 150, color: Colors.blue),
              Padding(
                padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Tài khoản", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Row(children: const [
                      Icon(Icons.notifications_none, color: Colors.white),
                      SizedBox(width: 20),
                      Icon(Icons.settings, color: Colors.white),
                    ]),
                  ],
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildProfileCard(),
                const SizedBox(height: 20),
                const Text("Quản lý tài khoản", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                _buildMenuOptions(context),
                const SizedBox(height: 20),
                _buildLogoutButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() => FutureBuilder<SharedPreferences>(
    future: SharedPreferences.getInstance(),
    builder: (context, snapshot) {
      String name = "Dược sĩ";
      if (snapshot.hasData) {
        name = snapshot.data!.getString('user_name') ?? "Dược sĩ";
      }
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)]
        ),
        child: Row(
          children: [
            const CircleAvatar(radius: 35, backgroundImage: NetworkImage('https://via.placeholder.com/150')),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const Text("DS123456", style: TextStyle(color: Colors.grey)),
                const Text("minhanh.pharmacy@gmail.com", style: TextStyle(fontSize: 12)),
              ],
            )
          ],
        ),
      );
    },
  );

  Widget _buildMenuOptions(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
    child: Column(
      children: [
        _adminMenu(context),
        _menuItem(Icons.person_outline, "Thông tin cá nhân"),
        _menuItem(Icons.lock_outline, "Đổi mật khẩu"),
        _menuItem(Icons.notifications_none, "Thông báo"),
        _menuItem(Icons.favorite_border, "Thuốc yêu thích"),
        _menuItem(Icons.history, "Lịch sử tra cứu"),
        _menuItem(Icons.cloud_download, "Tải dữ liệu"),
      ],
    ),
  );

  Widget _adminMenu(BuildContext context) => FutureBuilder<SharedPreferences>(
    future: SharedPreferences.getInstance(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const SizedBox.shrink();
      final role = snapshot.data!.getString('user_role') ?? "user";

      if (role != "admin") return const SizedBox.shrink();

      return ListTile(
        leading: const Icon(Icons.admin_panel_settings, color: Colors.red),
        title: const Text("Trang Quản trị", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        // ĐÃ BỎ 'const' TRƯỚC MaterialPageRoute
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen())),
      );
    },
  );

  Widget _menuItem(IconData icon, String title) => ListTile(
    leading: Icon(icon, color: Colors.blue),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right, size: 20),
    onTap: () {},
  );

  Widget _buildLogoutButton(BuildContext context) => OutlinedButton.icon(
    onPressed: () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_role');
      await prefs.remove('user_name');

      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        // ĐÃ BỎ 'const' TRƯỚC MaterialPageRoute
        MaterialPageRoute(builder: (context) => LoginScreen()),
            (route) => false,
      );
    },
    icon: const Icon(Icons.logout, color: Colors.red),
    label: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
    style: OutlinedButton.styleFrom(
        side: BorderSide(color: Colors.red.withOpacity(0.3))
    ),
  );
}