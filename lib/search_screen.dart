import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final List<String> _filters = ["Tất cả", "Thuốc", "Hoạt chất", "Triệu chứng", "Bệnh"];
  int _selectedFilter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Tìm kiếm", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
              child: const TextField(decoration: InputDecoration(icon: Icon(Icons.search), hintText: "Tìm thuốc, hoạt chất, triệu chứng...", border: InputBorder.none, suffixIcon: Icon(Icons.qr_code_scanner))),
            ),
            const SizedBox(height: 15),

            // 2. Các bộ lọc (Filter Chips)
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
            _buildSectionHeader("Tìm kiếm phổ biến", "Xem tất cả"),
            const SizedBox(height: 10),
            _buildPopularTags(),

            const SizedBox(height: 20),
            _buildSectionHeader("Kết quả tìm kiếm", ""),
            const SizedBox(height: 10),
            _buildSearchResultItem("Paracetamol 500mg", "Hoạt chất: Paracetamol", "Giảm đau - Hạ sốt", Colors.blue),
            _buildSearchResultItem("Amoxicillin 500mg", "Hoạt chất: Amoxicillin", "Kháng sinh - Penicillin", Colors.green),

            const SizedBox(height: 20),
            _buildSectionHeader("Lịch sử tìm kiếm", "Xóa tất cả"),
            _buildHistoryItem("Paracetamol 500mg"),
            _buildHistoryItem("Amoxicillin"),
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

  Widget _buildPopularTags() => Wrap(
    spacing: 10,
    children: ["Paracetamol", "Amoxicillin", "Vitamin C", "Omeprazole"].map((tag) => Chip(label: Text(tag))).toList(),
  );

  Widget _buildSearchResultItem(String name, String sub, String group, Color color) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
    child: ListTile(
      leading: Icon(Icons.medication, color: color, size: 30),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("$sub\nNhóm: $group"),
      trailing: const Icon(Icons.chevron_right),
    ),
  );

  Widget _buildHistoryItem(String term) => ListTile(
    leading: const Icon(Icons.history, color: Colors.grey),
    title: Text(term),
    trailing: const Icon(Icons.close, size: 18),
  );
}