import 'package:flutter/material.dart';
import 'package:shop_app/constants.dart';

import '../size_config.dart';

class RoundedIconBtn extends StatelessWidget {
  const RoundedIconBtn({
    super.key,
    required this.icon,
    required this.onPressed,
    this.showShadow = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: getProportionateScreenWidth(40),
      width: getProportionateScreenWidth(40),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          if (showShadow)
            BoxShadow(
              offset: const Offset(0, 6),
              blurRadius: 10,
              color: const Color(0xFFB0B0B0).withOpacity(0.2),
            ),
        ],
      ),
      child: IconButton(
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: kPrimaryColor,
          backgroundColor: Colors.white,
          shape: const CircleBorder(),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}
