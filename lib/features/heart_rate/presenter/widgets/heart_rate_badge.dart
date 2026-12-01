import 'package:flutter/material.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_info.dart';
import 'package:runmares/features/heart_rate/domain/heart_rate_zone.dart';

class HeartRateBadge extends StatelessWidget {
  const HeartRateBadge({required this.info, super.key});

  final HeartRateInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentZone = HeartRateZone.fromBpm(info.avgBpm);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: currentZone.color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.favorite_rounded,
            color: Color(0xFFEF4444),
            size: 18,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '${info.avgBpm} BPM Média · ${currentZone.label}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: currentZone.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
