import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class SkillChip extends StatelessWidget {
  final String label;
  final String? proficiency;
  final bool selected;
  final VoidCallback? onDeleted;
  final VoidCallback? onTap;

  const SkillChip({
    super.key,
    required this.label,
    this.proficiency,
    this.selected = false,
    this.onDeleted,
    this.onTap,
  });

  Color get _bgColor {
    if (selected) return AppTheme.primary.withAlpha(15);
    switch (proficiency?.toLowerCase()) {
      case 'expert':
        return const Color(0xFFEEF2FF);
      case 'intermediate':
        return const Color(0xFFECFEFF);
      default:
        return const Color(0xFFF8FAFC);
    }
  }

  Color get _textColor {
    if (selected) return AppTheme.primary;
    switch (proficiency?.toLowerCase()) {
      case 'expert':
        return AppTheme.primary;
      case 'intermediate':
        return AppTheme.secondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  Color get _borderColor {
    if (selected) return AppTheme.primary.withAlpha(60);
    switch (proficiency?.toLowerCase()) {
      case 'expert':
        return const Color(0xFFC7D2FE);
      case 'intermediate':
        return const Color(0xFFA5F3FC);
      default:
        return AppTheme.divider;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _borderColor, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (proficiency != null) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _textColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                  color: _textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
            ),
            if (onDeleted != null) ...[
              const SizedBox(width: 5),
              GestureDetector(
                onTap: onDeleted,
                child: Icon(Icons.close_rounded, size: 13, color: _textColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
