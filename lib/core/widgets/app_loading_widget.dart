import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

// Shimmer skeleton loading untuk list task
class AppLoadingWidget extends StatefulWidget {
  const AppLoadingWidget({super.key});

  @override
  State<AppLoadingWidget> createState() => _AppLoadingWidgetState();
}

class _AppLoadingWidgetState extends State<AppLoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  late final Animation<double> _shimmer = Tween<double>(
    begin: -1.5,
    end: 2.5,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, child) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _SkeletonCard(shimmer: _shimmer.value),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.shimmer});

  final double shimmer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(width: 24, height: 24, radius: 12, shimmer: shimmer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ShimmerBox(height: 14, radius: 6, shimmer: shimmer),
                    ),
                    const SizedBox(width: 8),
                    _ShimmerBox(width: 60, height: 22, radius: 100, shimmer: shimmer),
                  ],
                ),
                const SizedBox(height: 10),
                _ShimmerBox(height: 12, radius: 6, shimmer: shimmer),
                const SizedBox(height: 6),
                _ShimmerBox(width: 140, height: 12, radius: 6, shimmer: shimmer),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    this.width,
    required this.height,
    required this.radius,
    required this.shimmer,
  });

  final double? width;
  final double height;
  final double radius;
  final double shimmer;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: const [
              Color(0xFFEEEEEE),
              Color(0xFFF5F5F5),
              Color(0xFFE0E0E0),
              Color(0xFFF5F5F5),
              Color(0xFFEEEEEE),
            ],
            stops: [
              0.0,
              (shimmer - 0.3).clamp(0.0, 1.0),
              shimmer.clamp(0.0, 1.0),
              (shimmer + 0.3).clamp(0.0, 1.0),
              1.0,
            ],
          ),
        ),
      ),
    );
  }
}
