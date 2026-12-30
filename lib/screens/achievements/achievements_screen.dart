import 'package:flutter/material.dart';
import 'package:magic_king/core/app_services.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/achievements/partials/achievements_global_progress_partial.dart';
import 'package:magic_king/screens/achievements/partials/achievements_grid_partial.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';
import 'package:magic_king/widgets/starry_screen_shell.dart';

/// Tela de Conquistas (`05 - Config, Conquistas e Report · Col/Achievements`).
///
/// Depende apenas da interface [IAchievementsService].
class AchievementsScreen extends StatefulWidget {
  final IAchievementsService? service;

  const AchievementsScreen({
    super.key,
    this.service,
  });

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  late final IAchievementsService _service;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AppServices.instance.achievements;
  }

  void _handleClaim(String achievementId) {
    final claimed = _service.claimAchievement(achievementId);
    if (claimed && _service.lastClaimedMessage != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF24193D),
            content: Text(
              _service.lastClaimedMessage!,
              style: AppTypography.uiBold(
                size: 11.5,
                color: const Color(0xFF33E8B2),
              ),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StarryScreenShell(
      title: 'CONQUISTAS',
      titleColor: const Color(0xFFEAE4F8),
      trailing: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return AchievementsGlobalProgressPartial(
            completedCount: _service.completedCount,
            totalCount: _service.totalCount,
            progress: _service.globalProgress,
          );
        },
      ),
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return AchievementsGridPartial(
            items: _service.items,
            onClaimTap: _handleClaim,
          );
        },
      ),
    );
  }
}
