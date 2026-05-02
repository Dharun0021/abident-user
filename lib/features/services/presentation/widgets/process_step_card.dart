import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/service.dart';

class ProcessStepCard extends StatelessWidget {
  final ProcessStep step;
  final int index;
  final int total;

  const ProcessStepCard({
    super.key,
    required this.step,
    required this.index,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final isHighlighted = step.isHighlighted;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isHighlighted
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.7),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.background,
                  AppColors.background.withValues(alpha: 0.5),
                ],
              ),
        boxShadow: [
          BoxShadow(
            color: (isHighlighted ? AppColors.primary : Colors.grey)
                .withValues(alpha: 0.15),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Number and Icon
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.number,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: isHighlighted
                            ? Colors.white
                            : AppColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
                // Large Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? Colors.white.withValues(alpha: 0.2)
                        : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    step.icon,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              step.title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isHighlighted ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            // Description
            Text(
              step.description,
              style: TextStyle(
                fontSize: 14,
                color: isHighlighted
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            // Progress indicator at bottom
            if (index < total - 1)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Container(
                  height: 3,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? Colors.white.withValues(alpha: 0.4)
                        : AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
