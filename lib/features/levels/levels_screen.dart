import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../game/game_screen.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  static const int totalLevels = 100;

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final unlocked = storage.currentUnlockedLevel;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Levels',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.text,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEEF1FF), AppColors.background],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: totalLevels,
                itemBuilder: (context, index) {
                  final level = index + 1;
                  final isUnlocked = level <= unlocked;
                  final isCompleted = storage.completedLevels.contains(level);
                  final best = storage.bestMovesByLevel[level];

                  return _LevelTile(
                    level: level,
                    isUnlocked: isUnlocked,
                    isCompleted: isCompleted,
                    bestMoves: best,
                    onTap: isUnlocked
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => GameScreen(levelId: level),
                              ),
                            );
                          }
                        : null,
                  );
                },
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.isUnlocked,
    required this.isCompleted,
    required this.onTap,
    this.bestMoves,
  });

  final int level;
  final bool isUnlocked;
  final bool isCompleted;
  final int? bestMoves;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isUnlocked
        ? (isCompleted ? AppColors.success.withValues(alpha: 0.15) : Colors.white)
        : Colors.grey.shade200;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isUnlocked
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : Colors.grey.shade300,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!isUnlocked)
                Icon(Icons.lock, color: Colors.grey.shade500, size: 22)
              else
                Text(
                  '$level',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              if (isCompleted && bestMoves != null) ...[
                const SizedBox(height: 2),
                Text(
                  '$bestMoves',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
