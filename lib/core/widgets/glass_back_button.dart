import 'dart:ui';
import 'package:flutter/material.dart';

/// Frosted-glass back control used on secondary screens.
class GlassBackButton extends StatelessWidget {
  const GlassBackButton({super.key, this.onPressed, this.icon = Icons.arrow_back_rounded});
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(7),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: Colors.white.withValues(alpha: .075),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed ?? () => Navigator.of(context).maybePop(),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: .22)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white.withValues(alpha: .14), Colors.white.withValues(alpha: .025)],
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 19),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
