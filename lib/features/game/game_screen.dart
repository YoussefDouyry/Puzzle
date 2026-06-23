import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/sound_service.dart';
import '../../core/services/storage_service.dart';
import '../../shared/widgets/loading_widget.dart';
import 'logic/game_controller.dart';
import 'widgets/game_header.dart';
import 'widgets/tube_widget.dart';
import 'widgets/victory_dialog.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.levelId});

  final int levelId;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  bool _loading = true;
  bool _victoryShown = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      storage: context.read<StorageService>(),
      levelId: widget.levelId,
    );
    _init();
  }

  Future<void> _init() async {
    await _controller.loadLevel();
    if (mounted) setState(() => _loading = false);
    _controller.addListener(_onGameUpdate);
  }

  void _onGameUpdate() {
    if (_controller.isWon && !_victoryShown) {
      _victoryShown = true;
      context.read<SoundService>().playVictory();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showVictoryDialog();
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onGameUpdate);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showVictoryDialog() async {
    final hasNext = widget.levelId < 100;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => VictoryDialog(
        moves: _controller.moveCount,
        coinsEarned: _controller.coinsEarned,
        hasNextLevel: hasNext,
        onReplay: () {
          Navigator.of(ctx).pop();
          _victoryShown = false;
          _controller.restart();
        },
        onNext: () async {
          Navigator.of(ctx).pop();
          if (!hasNext) return;

          final adService = context.read<AdService>();
          await adService.maybeShowInterstitialAfterLevelComplete();

          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => GameScreen(levelId: widget.levelId + 1),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleUndo() async {
    final storage = context.read<StorageService>();
    final sound = context.read<SoundService>();
    final adService = context.read<AdService>();

    if (storage.coins >= GameController.undoCost) {
      final ok = await _controller.undo();
      if (ok) {
        await sound.playPour();
        await sound.vibrateLight();
      } else {
        _showSnack(AppStrings.notEnoughCoins);
      }
      return;
    }

    _showRewardChoice(
      title: AppStrings.watchAdForUndo,
      onCoins: () => _showSnack(AppStrings.notEnoughCoins),
      onAd: () async {
        final rewarded = await adService.showRewardedAd(
          onReward: () async {
            await storage.addCoins(50);
            await _controller.undo(free: true);
            await sound.playPour();
          },
        );
        if (!rewarded && mounted) {
          _showSnack('Ad not available');
        }
      },
    );
  }

  Future<void> _handleHint() async {
    final storage = context.read<StorageService>();
    final sound = context.read<SoundService>();
    final adService = context.read<AdService>();

    if (storage.coins >= GameController.hintCost) {
      final ok = await _controller.useHint();
      if (ok) await sound.playTap();
      if (mounted && _controller.hintMessage != null) {
        _showSnack(_controller.hintMessage!);
      }
      return;
    }

    _showRewardChoice(
      title: AppStrings.watchAdForHint,
      onCoins: () => _showSnack(AppStrings.notEnoughCoins),
      onAd: () async {
        final rewarded = await adService.showRewardedAd(
          onReward: () async {
            await _controller.useHint(free: true);
            await sound.playTap();
            if (mounted && _controller.hintMessage != null) {
              _showSnack(_controller.hintMessage!);
            }
          },
        );
        if (!rewarded && mounted) {
          _showSnack('Ad not available');
        }
      },
    );
  }

  void _showRewardChoice({
    required String title,
    required VoidCallback onCoins,
    required VoidCallback onAd,
  }) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: GoogleFonts.poppins(fontSize: 16)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.monetization_on, color: AppColors.secondary),
              title: Text(AppStrings.notEnoughCoins),
              onTap: () {
                Navigator.pop(ctx);
                onCoins();
              },
            ),
            ListTile(
              leading: const Icon(Icons.ondemand_video, color: AppColors.primary),
              title: const Text('Watch rewarded ad'),
              onTap: () {
                Navigator.pop(ctx);
                onAd();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _showPauseDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.pause, style: GoogleFonts.poppins()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text(AppStrings.home),
              onTap: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text(AppStrings.restart),
              onTap: () {
                Navigator.of(ctx).pop();
                _victoryShown = false;
                _controller.restart();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.resume),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();

    if (_loading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Loading level...'),
      );
    }

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final tubes = _controller.tubes;
        final tubeCount = tubes.length;
        final tubeWidth = (MediaQuery.of(context).size.width - 48) / 
            (tubeCount > 6 ? 5.5 : tubeCount.clamp(3, 6));

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFEEF1FF), AppColors.background],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  GameHeader(
                    levelId: widget.levelId,
                    moveCount: _controller.moveCount,
                    coins: storage.coins,
                    onPause: _showPauseDialog,
                    onRestart: () {
                      _victoryShown = false;
                      _controller.restart();
                    },
                    onUndo: _handleUndo,
                    onHint: _handleHint,
                  ),
                  if (_controller.hintMessage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        _controller.hintMessage!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(tubes.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: TubeWidget(
                                tube: tubes[index],
                                isSelected: _controller.selectedIndex == index,
                                width: tubeWidth.clamp(48, 72),
                                onTap: () async {
                                  final sound = context.read<SoundService>();
                                  final wasSelected =
                                      _controller.selectedIndex == index;
                                  _controller.selectTube(index);

                                  if (_controller.selectedIndex == index &&
                                      !wasSelected) {
                                    await sound.playTap();
                                  } else if (_controller.moveCount > 0) {
                                    await sound.playPour();
                                    await sound.vibrateLight();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
