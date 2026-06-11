import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';

class SplashBranding extends StatelessWidget {
  const SplashBranding({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppAssets.logo,
          width: 110,
          height: 110,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 16),

        Text(
          'Task Tracker',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.done,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
