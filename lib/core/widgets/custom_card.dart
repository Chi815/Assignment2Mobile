import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Consistent card container used across product listings, order items, etc.
class DoughMateCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? elevation;
  final VoidCallback? onTap;
  final bool bordered;

  const DoughMateCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.elevation,
    this.onTap,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    final widget = Card(
      elevation: elevation ?? 2,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );

    final withMargin = margin != null
        ? MarginContainer(
            margin: margin!,
            child: widget,
          )
        : widget;

    if (bordered) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider, width: 1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: withMargin,
        ),
      );
    }

    return withMargin;
  }
}

/// Container that applies margin to its child.
class MarginContainer extends StatelessWidget {
  final EdgeInsetsGeometry margin;
  final Widget child;

  const MarginContainer({
    super.key,
    required this.margin,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: child,
    );
  }
}

/// Small pill-shaped badge for status labels (e.g., order status, stock state).
class StatusBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const StatusBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.doughWarm,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? AppColors.crustBrown,
        ),
      ),
    );
  }
}
