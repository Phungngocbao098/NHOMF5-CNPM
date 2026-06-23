class Medicine {
  final int id;
  final String name;
  final String ingredient;
  final String usage;
  final String? imageUrl;

  Medicine({
    required this.id,
    required this.name,
    required this.ingredient,
    required this.usage,
    this.imageUrl,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      // Sử dụng .toInt() hoặc .toString() nếu API trả về kiểu dữ liệu không nhất quán
      id: (json['id'] is int) ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] ?? 'Không tên').toString(),
      ingredient: (json['ingredient'] ?? 'Chưa cập nhật').toString(),
      usage: (json['usage'] ?? 'Chưa cập nhật').toString(),

      // Xử lý logic URL ảnh ngay tại Model để tránh lỗi về sau
      imageUrl: json['image_url'] != null && json['image_url'].toString().isNotEmpty
          ? json['image_url'].toString()
          : null,
    );
  }

  // Tiện ích: Helper để lấy URL ảnh đầy đủ (rất hữu ích cho màn hình hiển thị)
  String get fullImageUrl {
    if (imageUrl == null || imageUrl!.isEmpty) return "";
    // Nếu trong DB đã lưu đầy đủ http, trả về nguyên bản
    if (imageUrl!.startsWith('http')) return imageUrl!;
    // Nếu chỉ lưu tên file, tự động gán Host của server vào
    return 'http://10.0.2.2:8000/static/$imageUrl';
  }
}