import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import các màn hình
import 'profile_screen.dart';
import 'search_medicine_screen.dart';
import 'admin_symptom_add_screen.dart';
import 'symptom_search_screen.dart';
import 'search_screen.dart';      // Màn hình Tìm kiếm
import 'favorite_screen.dart';   // Màn hình Yêu thích
import 'news_screen.dart';       // Màn hình Tin tức

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Khởi tạo danh sách các trang
    _pages = [
      const HomePageContent(),
      const SearchScreen(),
      const FavoriteScreen(),
      const NewsScreen(), // Đã kết nối trang Tin tức
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue.shade900,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Tìm kiếm"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: "Yêu thích"),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: "Tin tức"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Tài khoản"),
        ],
      ),
    );
  }
}

// Nội dung Trang chủ
class HomePageContent extends StatefulWidget {
  const HomePageContent({super.key});

  @override
  State<HomePageContent> createState() => _HomePageContentState();
}

class _HomePageContentState extends State<HomePageContent> {
  String _userName = "Dược sĩ";

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? "Dược sĩ";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),
              _buildSearchBar(),
              const SizedBox(height: 25),
              _buildActionGrid(context),
              const SizedBox(height: 30),
              _buildSectionTitle("Công cụ hỗ trợ"),
              const SizedBox(height: 15),
              _buildToolGrid(),
              const SizedBox(height: 30),
              _buildSectionTitle("Cập nhật & hướng dẫn", showAll: true),
              const SizedBox(height: 15),
              _buildUpdateCard(Icons.verified_user_outlined, "Cập nhật cảnh báo thuốc", "Thông tin mới về thuốc, cảnh báo an toàn, tác dụng không mong muốn."),
              const SizedBox(height: 12),
              _buildUpdateCard(Icons.menu_book_outlined, "Hướng dẫn chuyên môn", "Hướng dẫn sử dụng thuốc, phác đồ điều trị theo khuyến cáo mới nhất."),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => Row(
    children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Xin chào,", style: TextStyle(color: Colors.grey, fontSize: 14)),
        Text(_userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF0D1C49))),
      ]),
      const Spacer(),
      const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.notifications_none, color: Colors.black)),
    ],
  );

  Widget _buildSearchBar() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
    child: const TextField(decoration: InputDecoration(icon: Icon(Icons.search, color: Colors.grey), hintText: "Tìm thuốc, hoạt chất, liều dùng...", border: InputBorder.none)),
  );

  Widget _buildActionGrid(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    childAspectRatio: 1.2,
    mainAxisSpacing: 15,
    crossAxisSpacing: 15,
    children: [
      _bigActionButton("Tra cứu thuốc", Icons.medication, const Color(0xFFE3F2FD), const Color(0xFF1976D2), () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchMedicineScreen()));
      }),
      _bigActionButton("Tra cứu triệu chứng", Icons.medical_services, const Color(0xFFE8F5E9), const Color(0xFF388E3C), () async {
        final prefs = await SharedPreferences.getInstance();
        String? role = prefs.getString('role');
        if (!context.mounted) return;
        Navigator.push(context, MaterialPageRoute(builder: (_) => role == 'admin' ? const AdminSymptomAddScreen() : const SymptomSearchScreen()));
      }),
    ],
  );

  Widget _bigActionButton(String label, IconData icon, Color bgColor, Color iconColor, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 40, color: iconColor),
        const SizedBox(height: 10),
        Text(label, style: TextStyle(color: iconColor, fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
      ]),
    ),
  );

  Widget _buildSectionTitle(String title, {bool showAll = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0D1C49))),
      if (showAll) const Text("Xem tất cả >", style: TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.bold)),
    ],
  );

  Widget _buildToolGrid() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _toolItem("Tương tác", Icons.science_outlined),
      _toolItem("Tính liều", Icons.calculate_outlined),
      _toolItem("Dược thư", Icons.menu_book_outlined),
      _toolItem("Yêu thích", Icons.favorite_border),
    ],
  );

  Widget _toolItem(String label, IconData icon) => Column(
    children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)]), child: Icon(icon, color: Colors.blue)),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
    ],
  );

  Widget _buildUpdateCard(IconData icon, String title, String subtitle) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
    child: Row(
      children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: Colors.blue)),
        const SizedBox(width: 15),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
        ),
        const Icon(Icons.chevron_right, color: Colors.grey),
      ],
    ),
  );
}