import 'package:flutter/material.dart';
import '../models/skill.dart';
import '../core/theme.dart';

class SkillChip extends StatelessWidget {
  final Skill skill;
  final bool selected;
  final VoidCallback? onTap;

  const SkillChip({
    super.key,
    required this.skill,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(skill.name),
      selected: selected,
      onSelected: onTap != null ? (_) => onTap!() : null,
      selectedColor: AppTheme.primaryColor.withOpacity(0.1),
      checkmarkColor: AppTheme.primaryColor,
      side: BorderSide(
        color: selected ? AppTheme.primaryColor : AppTheme.borderColor,
        width: selected ? 1.5 : 1,
      ),
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryColor : AppTheme.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}
