import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Displays an exercise photo and a styled icon fallback if an asset is missing.
class ExerciseImage extends StatelessWidget {
  const ExerciseImage({
    super.key,
    required this.assetPath,
    required this.icon,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String assetPath;
  final IconData icon;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: AppColors.card,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.orange, size: 34),
            const SizedBox(height: 5),
            Text('EXERCISE', style: TextStyle(color: AppColors.muted, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}
