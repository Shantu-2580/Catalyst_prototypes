import 'package:flutter/material.dart';
import '../models/role_slot.dart';
import '../core/theme.dart';
import 'skill_chip.dart';
import 'commitment_badge.dart';

class RoleSlotCard extends StatelessWidget {
  final RoleSlot slot;
  final VoidCallback? onRemove;

  const RoleSlotCard({
    super.key,
    required this.slot,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    slot.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: onRemove,
                    color: AppTheme.textSecondary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            if (slot.filled) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'FILLED',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF059669),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: slot.requiredSkills
                  .map((skill) => SkillChip(skill: skill))
                  .toList(),
            ),
            const SizedBox(height: 8),
            CommitmentBadge(level: slot.minCommitment),
          ],
        ),
      ),
    );
  }
}
