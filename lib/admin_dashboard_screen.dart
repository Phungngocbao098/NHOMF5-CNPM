import 'package:flutter/material.dart';
import 'manage_users_screen.dart';
import 'medicine_menu_screen.dart';
import 'admin_symptom_add_screen.dart';
import 'management_list_screen.dart';
import 'statistics_screen.dart'; // Đảm bảo bạn đã tạo file này

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Bảng điều khiển Admin"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          // 1. Quản lý thuốc
          _adminCard(
            Icons.medication,
            "Quản lý thuốc",
            Colors.blue,
                () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => ManagementListScreen(
                    title: "Danh sách thuốc",
                    endpoint: "medicines",
                    addScreen: const MedicineMenuScreen()
                ))),
          ),
          // 2. Quản lý tài khoản
          _adminCard(
            Icons.people_alt,
            "Quản lý tài khoản",
            Colors.green,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageUsersScreen())),
          ),
          // 3. Quản lý triệu chứng
          _adminCard(
            Icons.medical_services,
            "Quản lý triệu chứng",
            Colors.purple,
                () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => ManagementListScreen(
                    title: "Danh sách triệu chứng",
                    endpoint: "symptoms",
                    addScreen: const AdminSymptomAddScreen()
                ))),
          ),
          // 4. Thống kê (Đã hoàn thiện)
          _adminCard(
            Icons.analytics,
            "Thống kê",
            Colors.orange,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatisticsScreen())),
          ),
        ],
      ),
    );
  }

  Widget _adminCard(IconData icon, String title, Color color, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4)
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 45, color: color),
          const SizedBox(height: 12),
          Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              textAlign: TextAlign.center
          ),
        ],
      ),
    ),
  );
}