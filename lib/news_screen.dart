import 'package:flutter/material.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Tin tức", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: const [Padding(padding: EdgeInsets.only(right: 15), child: Icon(Icons.notifications_none, color: Colors.black))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Ô tìm kiếm
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
              child: const TextField(decoration: InputDecoration(icon: Icon(Icons.search), hintText: "Tìm tin tức, chủ đề...", border: InputBorder.none)),
            ),
            const SizedBox(height: 15),

            // 2. Bộ lọc (Chips)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ["Tất cả", "Cảnh báo thuốc", "Hướng dẫn", "Nghiên cứu"].map((filter) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(label: Text(filter), onSelected: (_) {}),
                )).toList(),
              ),
            ),

            const SizedBox(height: 15),
            // 3. Banner
            Container(
              height: 150,
              decoration: BoxDecoration(color: Colors.blue.shade900, borderRadius: BorderRadius.circular(16)),
              child: const Center(child: Text("BANNER THÔNG TIN Y DƯỢC", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            ),

            const SizedBox(height: 20),
            _buildSectionHeader("Tin nổi bật", "Xem tất cả"),

            // 4. Danh sách tin tức
            _buildNewsItem("Cảnh báo về việc sử dụng thuốc giảm đau NSAIDs", "Bộ Y tế cảnh báo về nguy cơ biến chứng...", "12/05/2024"),
            _buildNewsItem("Cập nhật 15 thuốc mới được cấp phép lưu hành", "Danh sách 15 thuốc mới được Bộ Y tế...", "11/05/2024"),
            _buildNewsItem("Hướng dẫn điều trị tăng huyết áp mới 2024", "Cập nhật khuyến cáo điều trị từ Hiệp hội...", "10/05/2024"),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String action) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      Text(action, style: const TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.bold)),
    ],
  );

  Widget _buildNewsItem(String title, String sub, String date) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        Container(width: 80, height: 80, decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1),
          Text(date, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ])),
      ],
    ),
  );
}