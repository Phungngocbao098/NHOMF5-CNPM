import 'package:flutter/material.dart';
import 'medicine_detail_screen.dart';

class MedicineSearchResultScreen extends StatelessWidget {
  final List<dynamic> searchResults;
  final String query;

  const MedicineSearchResultScreen({
    super.key,
    required this.searchResults,
    required this.query
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Kết quả cho: $query"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: searchResults.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text("Không tìm thấy thuốc: '$query'", style: const TextStyle(fontSize: 16)),
          ],
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: searchResults.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final med = searchResults[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: const Icon(Icons.medication, color: Colors.blue),
            ),
            title: Text(med['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Nhóm: ${med['group'] ?? 'Chưa cập nhật'}"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MedicineDetailScreen(medicine: med),
                ),
              );
            },
          );
        },
      ),
    );
  }
}