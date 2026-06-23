import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SymptomSearchScreen extends StatefulWidget {
  const SymptomSearchScreen({super.key});

  @override
  State<SymptomSearchScreen> createState() => _SymptomSearchScreenState();
}

class _SymptomSearchScreenState extends State<SymptomSearchScreen> {
  List _symptoms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllSymptoms();
  }

  // Hàm lưu lịch sử tra cứu triệu chứng
  Future<void> _saveSearchHistory(String term, String type) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId != null) {
      try {
        await http.post(
          Uri.parse('http://10.0.2.2:8000/search-history/'),
          headers: {"Content-Type": "application/json"},
          body: json.encode({
            "user_id": userId,
            "search_term": term,
            "search_type": type
          }),
        );
      } catch (e) {
        debugPrint("Lỗi lưu lịch sử: $e");
      }
    }
  }

  Future<void> _loadAllSymptoms() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:8000/symptoms/'));
      if (response.statusCode == 200) {
        setState(() {
          _symptoms = json.decode(utf8.decode(response.bodyBytes));
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Lỗi kết nối: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Tra cứu triệu chứng", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
          : _symptoms.isEmpty
          ? const Center(child: Text("Không có triệu chứng nào được tìm thấy."))
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _symptoms.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = Map<String, dynamic>.from(_symptoms[index]);
          return Card(
            elevation: 3,
            shadowColor: Colors.blue.withOpacity(0.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.medical_services_outlined, color: Colors.blueAccent),
              ),
              title: Text(item['symptom_name'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Text("Nhấn để xem chi tiết", style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.blueAccent),
              onTap: () {
                // Ghi nhận lịch sử trước khi hiện chi tiết
                _saveSearchHistory(item['symptom_name'] ?? "Không tên", 'symptom');
                _showDetailDialog(item);
              },
            ),
          );
        },
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          const Icon(Icons.info_outline, color: Colors.blueAccent),
          const SizedBox(width: 10),
          Expanded(child: Text(item['symptom_name'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold))),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailSection("Thuốc gợi ý", item['suggested_medicine'] ?? "Đang cập nhật"),
            const SizedBox(height: 15),
            _buildDetailSection("Hướng dẫn", item['instruction'] ?? "Chưa có hướng dẫn."),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Đóng", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, String content) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(content, style: const TextStyle(fontSize: 15, height: 1.4)),
    ],
  );
}