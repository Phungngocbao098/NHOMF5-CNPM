import 'package:flutter/material.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final List<String> _filters = ["Tất cả", "Thuốc", "Hoạt chất", "Triệu chứng", "Ghi chú"];
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Yêu thích", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: const [Padding(padding: EdgeInsets.only(right: 15), child: Icon(Icons.notifications_none, color: Colors.black))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ô tìm kiếm
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
              child: const TextField(decoration: InputDecoration(icon: Icon(Icons.search), hintText: "Tìm trong danh sách yêu thích...", border: InputBorder.none, suffixIcon: Icon(Icons.tune))),
            ),
            const SizedBox(height: 15),

            // Bộ lọc ngang
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (index) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_filters[index]),
                    selected: _selectedFilter == index,
                    onSelected: (bool selected) => setState(() => _selectedFilter = index),
                    selectedColor: Colors.blue.shade700,
                    labelStyle: TextStyle(color: _selectedFilter == index ? Colors.white : Colors.black),
                  ),
                )),
              ),
            ),

            const SizedBox(height: 20),
            _buildSectionHeader("Thuốc yêu thích", "Xem tất cả"),
            _buildFavoriteMedicineItem("Paracetamol 500mg", "Giảm đau - Hạ sốt", Colors.blue),
            _buildFavoriteMedicineItem("Amoxicillin 500mg", "Kháng sinh - Penicillin", Colors.green),

            const SizedBox(height: 20),
            _buildSectionHeader("Hoạt chất yêu thích", "Xem tất cả"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: ["Paracetamol", "Amoxicillin", "Ibuprofen", "Metformin"].map((item) => Chip(label: Text(item))).toList(),
            ),

            const SizedBox(height: 20),
            _buildSectionHeader("Ghi chú yêu thích", "Xem tất cả"),
            const SizedBox(height: 10),
            _buildNoteItem("Lưu ý khi dùng Paracetamol", "12/05/2024"),
            _buildNoteItem("Phác đồ điều trị viêm họng", "10/05/2024"),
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

  Widget _buildFavoriteMedicineItem(String title, String group, Color iconColor) => Container(
    margin: const EdgeInsets.only(top: 10),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: ListTile(
      leading: Icon(Icons.medication, color: iconColor, size: 30),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("Nhóm: $group"),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [Icon(Icons.bookmark, color: Colors.blue), Icon(Icons.more_vert)],
      ),
    ),
  );

  Widget _buildNoteItem(String title, String date) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        const Icon(Icons.note_alt, color: Colors.orange),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey))])),
        const Icon(Icons.more_vert),
      ],
    ),
  );
}