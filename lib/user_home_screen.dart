import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'medicine_detail_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  List<dynamic> _medicines = [];
  bool _isLoading = false;

  // Hàm xây dựng URL ảnh an toàn (Dùng chung cho cả danh sách và chi tiết)
  String _buildImageUrl(dynamic imagePath) {
    if (imagePath == null || imagePath.toString().isEmpty || imagePath == "null") return "";
    String path = imagePath.toString();
    if (path.startsWith('http')) return path;
    return 'http://10.0.2.2:8000/static/$path';
  }

  Future<void> _searchMedicines(String query) async {
    if (query.isEmpty) {
      setState(() => _medicines = []);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final url = Uri.parse('http://10.0.2.2:8000/medicines/?q=$query');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Log dữ liệu nhận được để kiểm tra tính đồng nhất
        final data = json.decode(response.body);
        debugPrint("Dữ liệu nhận về: $data");
        setState(() => _medicines = data);
      }
    } catch (e) {
      debugPrint("Lỗi kết nối: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tra cứu dược phẩm"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: _searchMedicines,
              decoration: InputDecoration(
                hintText: "Nhập tên thuốc cần tìm...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _medicines.isEmpty
                ? const Center(child: Text("Không tìm thấy thuốc nào."))
                : ListView.builder(
              itemCount: _medicines.length,
              itemBuilder: (context, i) {
                final med = _medicines[i];
                final String imageUrl = _buildImageUrl(med['image_url']);

                // Kiểm tra log xem thuốc thứ i có URL không
                debugPrint("Thuốc ${med['name']} có URL: $imageUrl");

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: SizedBox(
                      width: 50,
                      height: 50,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                          errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.red),
                        )
                            : Container(color: Colors.grey[200], child: const Icon(Icons.medication)),
                      ),
                    ),
                    title: Text(med['name'] ?? "Không tên", style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(med['ingredient'] ?? "Chưa có hoạt chất"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => MedicineDetailScreen(medicine: med)
                    )),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}