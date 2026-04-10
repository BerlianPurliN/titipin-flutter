import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({super.key, required this.currentIndex});

  final Color _primaryColor = const Color(0xFFE56A2F);
  final Color _textSecondaryColor = const Color(0xFF9E9E9E);

  void _defaultNavigate(BuildContext context, int index) {
    // Mencegah navigasi jika user menekan tab halaman yang sedang aktif
    if (currentIndex == index) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/customer-dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/missions');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/chat');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/earnings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: 10,
      elevation: 10,
      shadowColor: _primaryColor.withOpacity(0.1),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(context, 0, Icons.home, "Home"),
            _buildNavItem(context, 1, Icons.explore_outlined, "Missions"),
            const SizedBox(width: 40), // Ruang untuk FAB di tengah
            _buildNavItem(context, 2, Icons.chat_bubble_outline, "Chat"),
            _buildNavItem(
              context,
              3,
              Icons.account_balance_wallet_outlined,
              "Earnings",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
  ) {
    bool isSelected = currentIndex == index;

    return InkWell(
      onTap: () => _defaultNavigate(context, index),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? _primaryColor : _textSecondaryColor,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? _primaryColor : _textSecondaryColor,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
