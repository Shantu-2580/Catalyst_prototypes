import 'package:flutter/material.dart';
import '../core/theme.dart';

class CommitmentBadge extends StatelessWidget {
  final String level;

  const CommitmentBadge({
    super.key,
    required this.level,
  });

  Color _getColor() {
    switch (level.toLowerCase()) {
      case 'high':
        return const Color(0xFF059669);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
        return const Color(0xFFEF4444);
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.flag,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            level,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
