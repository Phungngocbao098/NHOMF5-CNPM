import 'package:flutter/material.dart';
import 'medicine_input_screen.dart';

class MedicineMenuScreen extends StatelessWidget {
  const MedicineMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Quản lý thuốc"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Mục 1: Nhập liệu thuốc mới
          _menuItem(
              context,
              Icons.add_box,
              "Nhập thuốc mới",
                  () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MedicineInputScreen())
              )
          ),

          const SizedBox(height: 16),

          // Mục 2: Danh sách thuốc (Tra cứu)
          _menuItem(
              context,
              Icons.search,
              "Tra cứu thuốc",
                  () {
                // TODO: Nếu bạn tạo trang danh sách thuốc, hãy trỏ vào đây
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Tính năng tra cứu đang được cập nhật!")),
                );
              }
          ),

          const SizedBox(height: 16),

          // Mục 3: Tra cứu triệu chứng
          _menuItem(
              context,
              Icons.medication_outlined,
              "Tra cứu triệu chứng",
                  () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Tính năng triệu chứng đang được phát triển!")),
                );
              }
          ),
        ],
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4)
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        leading: Icon(icon, size: 30, color: Colors.blue),
        title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}