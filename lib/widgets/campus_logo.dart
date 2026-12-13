import 'package:flutter/material.dart';

class CampusLogo extends StatelessWidget {
  final double size;
  const CampusLogo({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_uhn.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.18),
          border: Border.all(color: const Color(0xFFF2C94C), width: 3),
        ),
        child: Icon(Icons.account_balance_rounded, size: size * 0.55, color: const Color(0xFF123B78)),
      ),
    );
  }
}
