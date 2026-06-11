import 'package:flutter/material.dart';

// Button reusable dengan loading state
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.type = AppButtonType.filled,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final AppButtonType type;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  Text(label),
                ],
              )
            : Text(label);

    final effectiveOnPressed = isLoading ? null : onPressed;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: switch (type) {
        AppButtonType.filled => FilledButton(
            onPressed: effectiveOnPressed,
            child: child,
          ),
        AppButtonType.outlined => OutlinedButton(
            onPressed: effectiveOnPressed,
            child: child,
          ),
        AppButtonType.text => TextButton(
            onPressed: effectiveOnPressed,
            child: child,
          ),
      },
    );
  }
}

enum AppButtonType { filled, outlined, text }
