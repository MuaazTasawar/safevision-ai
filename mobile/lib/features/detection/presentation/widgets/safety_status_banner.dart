import 'package:flutter/material.dart';
import '../../domain/entities/detection.dart';
import '../../../../core/constants/app_colors.dart';

class SafetyStatusBanner extends StatelessWidget {
  final DetectionResult result;

  const SafetyStatusBanner({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.isSafe ? AppColors.safe : AppColors.violation;
    final icon = result.isSafe ? Icons.verified_user : Icons.gpp_bad;
    final label = result.isSafe ? 'SAFE' : 'VIOLATION DETECTED';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withAlpha(38),   // 0.15 * 255 = 38
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withAlpha(128), // 0.5 * 255 = 128
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  '${result.violations} violation(s) • '
                  '${result.totalDetections} detection(s) • '
                  '${result.inferenceTimeMs.toStringAsFixed(0)}ms',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: result.safetyScore / 100,
                  backgroundColor: AppColors.surface,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  strokeWidth: 4,
                ),
                Center(
                  child: Text(
                    '${result.safetyScore.toInt()}',
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}