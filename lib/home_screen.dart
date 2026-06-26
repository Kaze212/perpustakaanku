import 'package:flutter/material.dart';
import 'app_database.dart';
import '../main.dart';
import 'buku_screen.dart';
import 'anggota_screen.dart';

class HomeScreen extends StatefulWidget {
  final String namaAplikasi;
  const HomeScreen({super.key, required this.namaAplikasi});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _sidebarOpen = false;

  static const Color kPrimary = Color(0xFF1A5276);
  static const Color kAccent = Color(0xFF2E86C1);

  void _toggleSidebar() => setState(() => _sidebarOpen = !_sidebarOpen);
  void _closeSidebar() => setState(() => _sidebarOpen = false);

  void _navigate(Widget screen) {
    _closeSidebar();
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: kPrimary,
        elevation: 0,
        leading: IconButton(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _sidebarOpen ? Icons.close : Icons.menu,
              key: ValueKey(_sidebarOpen),
              color: Colors.white,
            ),
          ),
          onPressed: _toggleSidebar,
        ),
        title: const Text(
          'Perpustakaan Digital',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // ── Konten Utama ─────────────────────────────────
          _buildHomeContent(),

          // ── Overlay gelap saat sidebar terbuka ──────────
          if (_sidebarOpen)
            GestureDetector(
              onTap: _closeSidebar,
              child: Container(color: Colors.black.withOpacity(0.4)),
            ),

          // ── Sidebar ──────────────────────────────────────
          AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            left: _sidebarOpen ? 0 : -220,
            top: 0,
            bottom: 0,
            width: 220,
            child: _buildSidebar(),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      color: kPrimary,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Menu',
                style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 8),
            _sidebarItem(
              label: 'Data Buku',
              icon: Icons.menu_book,
              onTap: () => _navigate(const BukuScreen()),
            ),
            _sidebarItem(
              label: 'Data Anggota',
              icon: Icons.people,
              onTap: () => _navigate(const AnggotaScreen()),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Perpustakaan Digital',
                style: TextStyle(color: Colors.white24, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarItem({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 14),
          Text(label,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.white38, size: 18),
        ]),
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header sambutan
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A5276), Color(0xFF2E86C1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.local_library, color: Colors.white, size: 36),
                SizedBox(height: 10),
                Text(
                  'Selamat Datang!',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Perpustakaan Digital',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Menu Utama',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A5276)),
          ),
          const SizedBox(height: 14),

          // Shortcut Cards
          Row(children: [
            Expanded(
              child: _shortcutCard(
                label: 'Data Buku',
                icon: Icons.menu_book,
                color: const Color(0xFF1A5276),
                onTap: () => _navigate(const BukuScreen()),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _shortcutCard(
                label: 'Data Anggota',
                icon: Icons.people,
                color: const Color(0xFF2E86C1),
                onTap: () => _navigate(const AnggotaScreen()),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _shortcutCard({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color),
          ),
        ]),
      ),
    );
  }
}
