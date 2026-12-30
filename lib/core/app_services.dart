import 'package:magic_king/core/performance/image_cache_policy.dart';
import 'package:magic_king/core/services/payment_gateway.dart';
import 'package:magic_king/core/services/player_session_service.dart';
import 'package:magic_king/core/services/wallet_service.dart';
import 'package:magic_king/screens/achievements/services/achievements_service.dart';
import 'package:magic_king/screens/missionsHub/services/missions_hub_service.dart';

/// Ponto de acesso fino aos serviços centrais compartilhados do Magic King.
///
/// Serviços de módulo recebem estas interfaces por construtor opcional
/// (com fallback para `AppServices.instance`), preservando testabilidade
/// e baixo acoplamento.
final class AppServices {
  final IWalletService wallet;
  final IPaymentGateway paymentGateway;
  final IPlayerSessionService session;
  final IImageCachePolicy imageCachePolicy;
  final IMissionsHubService missionsHub;
  final IAchievementsService achievements;

  const AppServices._({
    required this.wallet,
    required this.paymentGateway,
    required this.session,
    required this.imageCachePolicy,
    required this.missionsHub,
    required this.achievements,
  });

  factory AppServices._defaults() {
    final wallet = WalletService();
    return AppServices._(
      wallet: wallet,
      paymentGateway: SimulatedPaymentGateway(),
      session: PlayerSessionService(),
      imageCachePolicy: ImageCachePolicy(),
      missionsHub: MissionsHubService(wallet: wallet),
      achievements: AchievementsService(wallet: wallet),
    );
  }

  static AppServices? _instance;

  /// Instância ativa dos serviços compartilhados da aplicação.
  static AppServices get instance => _instance ??= AppServices._defaults();

  /// Substitui a instância global por dublês ou estados limpos em testes.
  static void resetForTesting({
    IWalletService? wallet,
    IPaymentGateway? paymentGateway,
    IPlayerSessionService? session,
    IImageCachePolicy? imageCachePolicy,
    IMissionsHubService? missionsHub,
    IAchievementsService? achievements,
  }) {
    final resolvedWallet = wallet ?? WalletService();
    _instance = AppServices._(
      wallet: resolvedWallet,
      paymentGateway: paymentGateway ?? SimulatedPaymentGateway(),
      session: session ?? PlayerSessionService(),
      imageCachePolicy: imageCachePolicy ?? ImageCachePolicy(),
      missionsHub: missionsHub ?? MissionsHubService(wallet: resolvedWallet),
      achievements: achievements ?? AchievementsService(wallet: resolvedWallet),
    );
  }
}
