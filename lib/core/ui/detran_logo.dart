import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DetranLogo extends StatelessWidget {
  const DetranLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.08),
      child: SvgPicture.asset(
        'assets/images/detran_logo.svg',
        fit: BoxFit.contain,
      ),
    );
  }
}
