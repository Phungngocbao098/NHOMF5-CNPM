import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  List users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  // Hàm lấy danh sách người dùng
  Future<void> _fetchUsers() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:8000/users'));
      if (response.statusCode == 200) {
        setState(() {
          users = json.decode(utf8.decode(response.bodyBytes));
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi tải danh sách!")));
      }
    }
  }

  // Hàm xóa tài khoản - Chấp nhận int userId
  Future<void> _deleteUser(int userId) async {
    try {
      // URL chuẩn: /users/1 (bỏ dấu / ở cuối để khớp với main.py)
      final url = Uri.parse('http://10.0.2.2:8000/users/$userId');
      final response = await http.delete(url);

      debugPrint("Kết quả xóa: ${response.statusCode}");

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đã xóa tài khoản!")));
        }
        _fetchUsers(); // Tải lại danh sách sau khi xóa
      } else {
        debugPrint("Lỗi server: ${response.body}");
      }
    } catch (e) {
      debugPrint("Lỗi kết nối: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quản lý tài khoản")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
          ? const Center(child: Text("Danh sách trống"))
          : ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          // Ép kiểu String an toàn cho name/email
          final String name = (user['full_name'] ?? "Không tên").toString();
          final String email = (user['email'] ?? "").toString();
          // Đảm bảo id luôn là int
          final int id = (user['id'] is int) ? user['id'] : int.tryParse(user['id'].toString()) ?? 0;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(name),
              subtitle: Text(email),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _confirmDelete(id, name),
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(int userId, String userName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận"),
        content: Text("Bạn có chắc muốn xóa tài khoản của '$userName'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          TextButton(
            onPressed: () {
              _deleteUser(userId);
              Navigator.pop(context);
            },
            child: const Text("Xóa", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}