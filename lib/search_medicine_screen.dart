import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'medicine_detail_screen.dart';

class SearchMedicineScreen extends StatefulWidget {
  const SearchMedicineScreen({super.key});

  @override
  State<SearchMedicineScreen> createState() => _SearchMedicineScreenState();
}

class _SearchMedicineScreenState extends State<SearchMedicineScreen> {
  List<Map<String, dynamic>> allMedicines = [];
  List<Map<String, dynamic>> filteredMedicines = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMedicines();
  }

  // Hàm lưu lịch sử tra cứu
  Future<void> _saveSearchHistory(String term, String type) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id'); // Đảm bảo bạn đã lưu user_id khi đăng nhập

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

  Future<void> fetchMedicines() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:8000/medicines/'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          allMedicines = data.map((item) => Map<String, dynamic>.from(item)).toList();
          filteredMedicines = allMedicines;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Lỗi kết nối: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _runFilter(String enteredKeyword) {
    setState(() {
      filteredMedicines = allMedicines
          .where((med) => (med['name'] ?? "")
          .toLowerCase()
          .contains(enteredKeyword.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Tra cứu thuốc", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _buildSearchBox(),
          Expanded(
            child: filteredMedicines.isEmpty
                ? const Center(child: Text("Không tìm thấy thuốc nào."))
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: filteredMedicines.length,
              itemBuilder: (context, index) => _medicineCard(filteredMedicines[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() => Container(
    padding: const EdgeInsets.all(16),
    color: Colors.white,
    child: TextField(
      onChanged: (value) => _runFilter(value),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[100],
        hintText: "Nhập tên thuốc cần tìm...",
        prefixIcon: const Icon(Icons.search, color: Colors.blue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );

  Widget _medicineCard(Map<String, dynamic> medicine) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.all(12),
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.medication, color: Colors.blue, size: 28),
      ),
      title: Text(
        medicine['name'] ?? "Không tên",
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          "Nhóm: ${medicine['medicine_group'] ?? 'Chưa cập nhật'}",
          style: TextStyle(color: Colors.grey[600]),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.blue),
      onTap: () {
        // TÍNH NĂNG MỚI: Gọi hàm lưu lịch sử khi nhấn vào thuốc
        _saveSearchHistory(medicine['name'], 'medicine');

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MedicineDetailScreen(medicine: medicine),
          ),
        );
      },
    ),
  );
}