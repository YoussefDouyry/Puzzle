import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/primary_button.dart';

class VictoryDialog extends StatelessWidget {
  const VictoryDialog({
    super.key,
    required this.moves,
    required this.coinsEarned,
    required this.onNext,
    required this.onReplay,
    required this.hasNextLevel,
  });

  final int moves;
  final int coinsEarned;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final bool hasNextLevel;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: AppColors.secondary),
            const SizedBox(height: 12),
            Text(
              AppStrings.levelCompleted,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${AppStrings.moves}: $moves',
              style: GoogleFonts.poppins(fontSize: 16, color: AppColors.text),
            ),
            const SizedBox(height: 8),
            Text(
              '${AppStrings.coinsEarned}: +$coinsEarned',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 24),
            if (hasNextLevel)
              PrimaryButton(
                label: AppStrings.nextLevel,
                icon: Icons.arrow_forward,
                onPressed: onNext,
              ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: AppStrings.replay,
              icon: Icons.replay,
              outlined: true,
              onPressed: onReplay,
            ),
          ],
        ),
      ),
    );
  }
}
