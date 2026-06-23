import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MedicineDetailScreen extends StatelessWidget {
  final Map<String, dynamic> medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  // Hàm bổ trợ để lấy URL ảnh đầy đủ
  String _getImageUrl(dynamic url) {
    // Ép kiểu an toàn sang String
    String urlStr = url?.toString() ?? "";
    if (urlStr.isEmpty) return "";

    // Nếu URL không chứa http, tự động gắn prefix của server
    if (!urlStr.startsWith('http')) {
      return 'http://10.0.2.2:8000/static/$urlStr';
    }
    return urlStr;
  }

  @override
  Widget build(BuildContext context) {
    // Lấy dữ liệu với fallback an toàn
    final String imageUrl = _getImageUrl(medicine['image_url']);
    final String name = medicine['name']?.toString() ?? "Chi tiết thuốc";

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiển thị ảnh với CachedNetworkImage
            if (imageUrl.isNotEmpty)
              Center(
                child: Container(
                  height: 250,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey[200],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
              ),

            // Các trường thông tin chi tiết
            _buildSection("Hoạt chất", medicine['ingredient']),
            _buildSection("Nhóm thuốc", medicine['medicine_group']),
            _buildSection("Công dụng", medicine['usage']),
            _buildSection("Liều dùng", medicine['dosage']),
            _buildSection("Chống chỉ định", medicine['contraindications']),
            _buildSection("Tác dụng phụ", medicine['side_effects']),
            _buildSection("Nhà sản xuất", medicine['manufacturer']),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, dynamic content) {
    // Xử lý dữ liệu hiển thị an toàn
    final String text = (content != null && content.toString().trim().isNotEmpty)
        ? content.toString()
        : "Chưa cập nhật thông tin";

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}