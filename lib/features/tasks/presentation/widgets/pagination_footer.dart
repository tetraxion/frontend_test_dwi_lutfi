import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class PaginationFooter extends StatelessWidget {
  const PaginationFooter({
    super.key,
    required this.hasMore,
    required this.loaded,
    required this.total,
  });

  final bool hasMore;
  final int loaded;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: hasMore
            ? Column(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Showing $loaded of $total',
                    style: const TextStyle(fontSize: 12, color: Colors.black38),
                  ),
                ],
              )
            : Text(
                'All $total tasks loaded',
                style: const TextStyle(fontSize: 12, color: Colors.black38),
              ),
      ),
    );
  }
}
