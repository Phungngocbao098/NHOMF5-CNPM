import 'package:flutter/material.dart'; // Quan trọng nhất: Cung cấp Widget
import 'package:http/http.dart' as http;  // Để gọi API
import 'dart:convert';                  // Để dùng json.encode

class AddMedicineScreen extends StatelessWidget {
  const AddMedicineScreen({super.key}); // Thêm constructor này để hết lỗi "Class"

  // Sử dụng list để quản lý các Controller
  static final List<TextEditingController> _controllers =
  List.generate(9, (index) => TextEditingController());

  static final List<String> _labels = [
    "Tên thuốc", "Hoạt chất", "Nhóm thuốc", "Công dụng",
    "Liều dùng", "Chống chỉ định", "Tác dụng phụ", "Nhà sản xuất", "Link hình ảnh"
  ];

  Future<void> _submit(BuildContext context) async {
    final url = Uri.parse('http://10.0.2.2:8000/medicines/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "name": _controllers[0].text,
          "ingredient": _controllers[1].text,
          "group": _controllers[2].text,
          "usage": _controllers[3].text,
          "dosage": _controllers[4].text,
          "contraindications": _controllers[5].text,
          "side_effects": _controllers[6].text,
          "manufacturer": _controllers[7].text,
          "image_url": _controllers[8].text,
        }),
      );

      if (response.statusCode == 201) {
        if (!context.mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Thêm thuốc thành công!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lỗi kết nối!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nhập thuốc mới")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 9,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TextField(
            controller: _controllers[i],
            decoration: InputDecoration(
              labelText: _labels[i],
              border: const OutlineInputBorder(),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _submit(context),
        child: const Icon(Icons.save),
      ),
    );
  }
}