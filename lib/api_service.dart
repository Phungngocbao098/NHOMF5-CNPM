import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Lưu lịch sử tra cứu vào Database thông qua API
/// [term]: Từ khóa tìm kiếm
/// [type]: 'medicine' hoặc 'symptom'
Future<void> saveSearchHistory(String term, String type) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');

    if (userId == null) {
      debugPrint("Lỗi: Không tìm thấy user_id trong SharedPreferences.");
      return;
    }

    final url = Uri.parse('http://10.0.2.2:8000/search-history/');

    // Đảm bảo dữ liệu gửi đi khớp hoàn toàn với schema của FastAPI
    final payload = {
      "user_id": userId,
      "search_term": term,
      "search_type": type,
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(payload),
    );

    // Kiểm tra kết quả
    if (response.statusCode == 200 || response.statusCode == 201) {
      debugPrint("Thành công: Đã lưu lịch sử '$term' cho user ID $userId");
    } else {
      // Log lỗi từ server để bạn biết nếu sai Schema
      debugPrint("Lỗi Server (${response.statusCode}): ${response.body}");
    }
  } catch (e) {
    debugPrint("Lỗi kết nối tới API lịch sử: $e");
  }
}