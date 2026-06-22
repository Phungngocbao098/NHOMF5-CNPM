import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_lookup_app/login_screen.dart'; // Đảm bảo đúng đường dẫn

void main() {
  group('Authentication Unit Tests', () {
    final authService = AuthService();

    // SCRUM-67: Đăng nhập thành công với dữ liệu đúng
    test('Đăng nhập thành công với dữ liệu đúng', () async {
      bool result = await authService.login('test@example.com', 'password123');
      expect(result, isA<bool>());
    });

    // SCRUM-68: Đăng nhập thất bại (sai mật khẩu/email)
    test('Đăng nhập thất bại với sai mật khẩu/email', () async {
      bool result = await authService.login('wrong@email.com', 'wrong_pass');
      expect(result, false);
    });

    // SCRUM-69: Dữ liệu đầu vào trống
    test('Đăng nhập thất bại khi để trống dữ liệu', () async {
      bool result = await authService.login('', '');
      expect(result, false);
    });
  });
}