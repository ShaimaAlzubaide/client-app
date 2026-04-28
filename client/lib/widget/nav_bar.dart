import 'package:flutter/material.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.1),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          NavItem(
            iconPath: 'assets/images/rectangle-list-regular.svg',
            label: 'قائمة المناديب',
            onTap: () {
              // تفعيل هذا لاحقًا عند ربط الشاشات
            },
          ),
          NavItem(
            iconPath: 'assets/images/truck-fast-solid.svg',
            label: 'زبون لديه',
            onTap: () {
              // تفعيل هذا لاحقًا عند ربط الشاشة الأخرى
            },
          ),
        ],
      ),
    );
  }
}

class NavItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onTap;

  const NavItem({
    required this.iconPath,
    required this.label,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Image.asset(iconPath, width: 40, height: 40),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
