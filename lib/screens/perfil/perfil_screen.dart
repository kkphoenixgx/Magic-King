import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/screens/perfil/components/edit_bio_dialog.dart';
import 'package:magic_king/screens/perfil/partials/perfil_bottom_cards_partial.dart';
import 'package:magic_king/screens/perfil/partials/perfil_hero_card_partial.dart';
import 'package:magic_king/screens/perfil/services/perfil_service.dart';
import 'package:magic_king/screens/shop/services/shop_service.dart';
import 'package:magic_king/screens/shop/shop_sceen.dart';
import 'package:magic_king/widgets/popUps/cardZoom/card_zoom_modal.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';
import 'package:magic_king/widgets/starry_screen_shell.dart';

/// Tela de Perfil do Duelista (`04 - Perfil e Loja · Col/Perfil`).
///
/// Consome apenas a interface [IProfileService].
class PerfilScreen extends StatefulWidget {
  final IProfileService? service;

  const PerfilScreen({
    super.key,
    this.service,
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final IProfileService _service;
  late final bool _ownsService;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? PerfilService();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _copyPlayerId() {
    Clipboard.setData(ClipboardData(text: _service.identity.idCode));
    _service.markIdCopied();
  }

  void _openShop() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ShopSceen(initialCategory: ShopCategory.dimas),
      ),
    );
  }

  void _inspectMainDeckCard() {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xB3090514),
      builder: (_) => const CardZoomModal(card: CardZoomData.guardianSample),
    );
  }

  Future<void> _openEditBioDialog() async {
    final updated = await showDialog<String>(
      context: context,
      barrierColor: const Color(0xB3090514),
      builder: (_) => EditBioDialog(initialBio: _service.identity.bio),
    );
    if (!mounted || updated == null) return;
    _service.updateBio(updated);
  }

  @override
  Widget build(BuildContext context) {
    return StarryScreenShell(
      title: 'PERFIL DO DUELISTA',
      trailing: StarryBubbleButton(
        label: 'PAYMENT / COMPRAS',
        icon: AppIcons.creditCard,
        height: 36,
        fontSize: 12.5,
        useExcalifont: false,
        onTap: _openShop,
      ),
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return Column(
            children: [
              PerfilHeroCardPartial(
                identity: _service.identity,
                idCopied: _service.idCopied,
                onCopyIdTap: _copyPlayerId,
                onEditBioTap: _openEditBioDialog,
              ).animate().fadeIn(duration: 240.ms).slideY(
                    begin: 0.06,
                    end: 0,
                    curve: Curves.easeOutCubic,
                  ),
              SizedBox(height: 10.r),
              Expanded(
                child: PerfilBottomCardsPartial(
                  mainDeck: _service.mainDeck,
                  recentMatches: _service.recentMatches,
                  onMainDeckTap: _inspectMainDeckCard,
                ).animate().fadeIn(delay: 80.ms, duration: 260.ms),
              ),
            ],
          );
        },
      ),
    );
  }
}
