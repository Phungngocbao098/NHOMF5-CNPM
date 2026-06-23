import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminSymptomAddScreen extends StatefulWidget {
  const AdminSymptomAddScreen({super.key});

  @override
  State<AdminSymptomAddScreen> createState() => _AdminSymptomAddScreenState();
}

class _AdminSymptomAddScreenState extends State<AdminSymptomAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptomController = TextEditingController();
  final _medicineController = TextEditingController();
  final _instructionController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/symptoms/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'symptom_name': _symptomController.text.trim(),
          'suggested_medicine': _medicineController.text.trim(),
          'instruction': _instructionController.text.trim(),
          'note': _noteController.text.trim(),
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Thêm triệu chứng thành công!"), backgroundColor: Colors.green),
        );
        _formKey.currentState!.reset(); // Xóa form sau khi lưu
        _symptomController.clear();
        _medicineController.clear();
        _instructionController.clear();
        _noteController.clear();
      } else {
        throw Exception('Server phản hồi lỗi: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi kết nối: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text("Quản lý triệu chứng", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildField("Tên triệu chứng", _symptomController, Icons.sick, TextInputAction.next),
            _buildField("Tên thuốc gợi ý", _medicineController, Icons.medication, TextInputAction.next),
            _buildField("Hướng dẫn sử dụng", _instructionController, Icons.description, TextInputAction.newline, maxLines: 3),
            _buildField("Lưu ý", _noteController, Icons.warning_amber, TextInputAction.done, maxLines: 2),
            const SizedBox(height: 30),
            SizedBox(
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: _isLoading ? null : _submitData,
                child: _isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("LƯU THÔNG TIN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, IconData icon, TextInputAction action, {int maxLines = 1}) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      textInputAction: action,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
      validator: (val) => val == null || val.trim().isEmpty ? 'Vui lòng nhập $label' : null,
    ),
  );

  @override
  void dispose() {
    _symptomController.dispose();
    _medicineController.dispose();
    _instructionController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}