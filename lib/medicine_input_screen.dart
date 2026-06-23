import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class MedicineInputScreen extends StatefulWidget {
  const MedicineInputScreen({super.key});

  @override
  State<MedicineInputScreen> createState() => _MedicineInputScreenState();
}

class _MedicineInputScreenState extends State<MedicineInputScreen> {
  // Tạo 8 controller cho 8 trường thông tin
  final List<TextEditingController> _controllers = List.generate(8, (index) => TextEditingController());

  final List<String> _labels = [
    "Tên thuốc", "Hoạt chất", "Nhóm thuốc", "Công dụng",
    "Liều dùng", "Chống chỉ định", "Tác dụng phụ", "Nhà sản xuất"
  ];

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _submitMedicine() async {
    if (_controllers[0].text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Vui lòng nhập tên thuốc!")));
      return;
    }

    setState(() => _isUploading = true);
    try {
      String? imageUrl;

      // 1. Upload ảnh trước
      if (_imageFile != null) {
        var request = http.MultipartRequest('POST', Uri.parse('http://10.0.2.2:8000/upload-image/'));
        request.files.add(await http.MultipartFile.fromPath('file', _imageFile!.path));
        var res = await request.send();

        if (res.statusCode == 200) {
          var responseData = json.decode(await res.stream.bytesToString());
          imageUrl = responseData['file_url'];
        }
      }

      // 2. Gửi dữ liệu thuốc lên server (Đã sửa key "group" thành "medicine_group")
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/medicines/'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "name": _controllers[0].text,
          "ingredient": _controllers[1].text,
          "medicine_group": _controllers[2].text, // KEY ĐÃ ĐỔI ĐỂ KHỚP VỚI BACKEND
          "usage": _controllers[3].text,
          "dosage": _controllers[4].text,
          "contraindications": _controllers[5].text,
          "side_effects": _controllers[6].text,
          "manufacturer": _controllers[7].text,
          "image_url": imageUrl ?? ""
        }),
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lưu thuốc thành công!")));
        Navigator.pop(context);
      } else {
        throw Exception("Lỗi server: ${response.statusCode}");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nhập thông tin thuốc")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildImagePicker(),
          const SizedBox(height: 20),
          ...List.generate(8, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TextField(
              controller: _controllers[i],
              decoration: InputDecoration(
                labelText: _labels[i],
                border: const OutlineInputBorder(),
              ),
              maxLines: (i == 3 || i == 5 || i == 6) ? 3 : 1,
            ),
          )),
          ElevatedButton(
            onPressed: _isUploading ? null : _submitMedicine,
            child: _isUploading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text("LƯU THUỐC"),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker() => GestureDetector(
    onTap: _pickImage,
    child: Container(
      height: 200,
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
      child: _imageFile == null
          ? const Icon(Icons.add_a_photo, size: 50)
          : Image.file(_imageFile!, fit: BoxFit.cover),
    ),
  );
}