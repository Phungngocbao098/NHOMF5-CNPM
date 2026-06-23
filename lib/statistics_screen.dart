import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, dynamic> _stats = {"total_medicines": 0, "total_symptoms": 0, "total_users": 0};

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    final response = await http.get(Uri.parse('http://10.0.2.2:8000/stats/'));
    if (response.statusCode == 200) {
      setState(() => _stats = json.decode(response.body));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thống kê hệ thống")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Hiển thị dạng biểu đồ tròn
            Expanded(
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(value: (_stats['total_medicines'] ?? 0).toDouble(), title: 'Thuốc', color: Colors.blue),
                    PieChartSectionData(value: (_stats['total_symptoms'] ?? 0).toDouble(), title: 'Triệu chứng', color: Colors.purple),
                    PieChartSectionData(value: (_stats['total_users'] ?? 0).toDouble(), title: 'Người dùng', color: Colors.green),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Hiển thị danh sách số liệu
            _statCard("Tổng số thuốc", "${_stats['total_medicines']}", Colors.blue),
            _statCard("Tổng số triệu chứng", "${_stats['total_symptoms']}", Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, Color color) => Card(
    child: ListTile(
      leading: Icon(Icons.analytics, color: color),
      title: Text(title),
      trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    ),
  );
}