import 'package:magic_king/screens/field/models/field_card_models.dart';
import 'package:magic_king/screens/field/models/field_lane_zone_effect.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Contrato explícito do serviço de cache local de metadados de cartas do campo
/// (`RF-UI-05`), permitindo inspeção instantânea sem novas chamadas de rede.
abstract interface class ICardMetadataCacheService {
  /// Arte padrão de fallback da frente de cartas.
  static const String fallbackFrontAsset =
      'assets/images/cards/frente/placeholder.png';

  /// Arte padrão de fallback do verso de cartas.
  static const String fallbackBackAsset =
      'assets/images/cards/fundo/placeholder_fundo.png';

  /// Quantidade de cartas atualmente indexadas no cache.
  int get cachedCount;

  /// Retorna `true` se o `cardId` já estiver presente no cache local.
  bool contains(String cardId);

  /// Retorna os metadados da carta para [cardId], sempre garantindo fallback
  /// seguro para `placeholder.png` e `placeholder_fundo.png`.
  FieldCardMetadata getMetadata(String cardId);

  /// Aquece ou atualiza o cache local com metadados recebidos do backend.
  void warmUpFromBackendPayload(Iterable<FieldCardMetadata> payload);

  /// Remove todas as entradas do cache local.
  void clear();
}

/// Implementação padrão em memória de [ICardMetadataCacheService], pré-populada
/// com o catálogo rico de metadados mock da Fase 1.
class CardMetadataCacheService implements ICardMetadataCacheService {
  final Map<String, FieldCardMetadata> _entries = <String, FieldCardMetadata>{};

  CardMetadataCacheService({
    bool seedDefaultCatalog = true,
  }) {
    if (seedDefaultCatalog) {
      warmUpFromBackendPayload(_defaultPhase1Catalog);
    }
  }

  @override
  int get cachedCount => _entries.length;

  @override
  bool contains(String cardId) => _entries.containsKey(cardId);

  @override
  FieldCardMetadata getMetadata(String cardId) {
    final existing = _entries[cardId];
    if (existing != null) {
      return _ensureValidAssets(existing);
    }
    return _buildFallbackMetadata(cardId);
  }

  @override
  void warmUpFromBackendPayload(Iterable<FieldCardMetadata> payload) {
    for (final item in payload) {
      _entries[item.cardId] = _ensureValidAssets(item);
    }
  }

  @override
  void clear() {
    _entries.clear();
  }

  FieldCardMetadata _ensureValidAssets(FieldCardMetadata metadata) {
    final hasValidFront = metadata.frontAssetPath.trim().isNotEmpty;
    final hasValidBack = metadata.backAssetPath.trim().isNotEmpty;
    if (hasValidFront && hasValidBack) return metadata;

    return metadata.copyWith(
      frontAssetPath: hasValidFront
          ? metadata.frontAssetPath
          : ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: hasValidBack
          ? metadata.backAssetPath
          : ICardMetadataCacheService.fallbackBackAsset,
    );
  }

  FieldCardMetadata _buildFallbackMetadata(String cardId) {
    final readableName = cardId
        .split('_')
        .where((part) => part.isNotEmpty)
        .map(
          (part) => '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');

    return FieldCardMetadata(
      cardId: cardId,
      name: readableName.isEmpty ? 'Carta Arcana' : readableName,
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Feitiço',
      elementName: 'Arcano',
      elementAssetPath: ElementAssets.arcano,
      manaCost: 1,
      damageText: '1d6',
      lifeText: '—',
      effectTitle: 'Essência Desconhecida',
      effectDescription:
          'Metadado aguardando sincronização completa do backend. Exibe arte padrão segura.',
      synergyTags: const ['Arcano'],
      cycleTurns: 2,
      isOnePerBattle: false,
      rankLabel: 'Comum',
    );
  }

  static const List<FieldCardMetadata> _defaultPhase1Catalog = [
    FieldCardMetadata(
      cardId: 'fenix_de_cura',
      name: 'Fênix de Cura',
      frontAssetPath: 'assets/images/cards/frente/fenix_de_cura.png',
      backAssetPath: 'assets/images/cards/fundo/fenix_de_cura_fundo.png',
      typeLabel: 'Monstro',
      elementName: 'Cura',
      elementAssetPath: ElementAssets.cura,
      manaCost: 3,
      damageText: '2d6',
      lifeText: '6',
      effectTitle: 'Renascimento Solar',
      effectDescription:
          'Ao entrar na faixa ou sofrer DUB no Ciclo Temporal, restaura +2 de vida ao controlador e concede +1 de defesa na faixa.',
      synergyTags: ['Cura', 'Fogo', 'Ciclo'],
      cycleTurns: 2,
      isOnePerBattle: true,
      rankLabel: 'Ouro',
      appliesZoneEffect: FieldLaneZoneEffect.burning,
    ),
    FieldCardMetadata(
      cardId: 'guardiao_temporal',
      name: 'Guardião Temporal',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Monstro',
      elementName: 'Tempo',
      elementAssetPath: ElementAssets.tempo,
      manaCost: 2,
      damageText: '1d6',
      lifeText: '5',
      effectTitle: 'Âncora de Cronos',
      effectDescription:
          'Reduz em 1 o tempo restante da próxima carta aliada que entrar no Ciclo Temporal.',
      synergyTags: ['Tempo', 'DUB'],
      cycleTurns: 3,
      isOnePerBattle: false,
      rankLabel: 'Prata',
    ),
    FieldCardMetadata(
      cardId: 'engrenagem_arcana',
      name: 'Engrenagem Arcana',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Artefato',
      elementName: 'Arcano',
      elementAssetPath: ElementAssets.arcano,
      manaCost: 1,
      damageText: '—',
      lifeText: '3',
      effectTitle: 'Pulso de Engrenagens',
      effectDescription:
          'Gera +1 Engrenagem no início do turno e aumenta em +1 o valor B do dado desta faixa.',
      synergyTags: ['Arcano', 'Engrenagens', 'Dado B'],
      cycleTurns: 2,
      isOnePerBattle: false,
      rankLabel: 'Bronze',
    ),
    FieldCardMetadata(
      cardId: 'escudo_jade',
      name: 'Escudo de Jade',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Defesa',
      elementName: 'Defensivo',
      elementAssetPath: ElementAssets.defensivo,
      manaCost: 2,
      damageText: '—',
      lifeText: '7',
      effectTitle: 'Muralha Esmeralda',
      effectDescription:
          'Absorve até 3 de dano de combate na faixa e concede +1 Defesa Global enquanto permanecer ativa.',
      synergyTags: ['Defensivo', 'Proteção'],
      cycleTurns: 2,
      isOnePerBattle: false,
      rankLabel: 'Prata',
    ),
    FieldCardMetadata(
      cardId: 'lamina_solar',
      name: 'Lâmina Solar',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Ataque',
      elementName: 'Luz',
      elementAssetPath: ElementAssets.luz,
      manaCost: 2,
      damageText: '2d6+1',
      lifeText: '3',
      effectTitle: 'Corte Radiante',
      effectDescription:
          'Causa dano adicional igual ao valor B do dado na faixa central (D3).',
      synergyTags: ['Luz', 'D3', 'Ofensivo'],
      cycleTurns: 3,
      isOnePerBattle: false,
      rankLabel: 'Ouro',
      appliesZoneEffect: FieldLaneZoneEffect.illuminated,
    ),
    FieldCardMetadata(
      cardId: 'selo_abismo',
      name: 'Selo do Abismo',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Maldição',
      elementName: 'Abismo',
      elementAssetPath: ElementAssets.abismo,
      manaCost: 3,
      damageText: '1d6+2',
      lifeText: '4',
      effectTitle: 'Eco Corrompido',
      effectDescription:
          'Aplica +1 Corrupção ao adversário e atrasa em 1 posição a carta inimiga mais próxima no Ciclo.',
      synergyTags: ['Abismo', 'Corrupção', 'Controle'],
      cycleTurns: 4,
      isOnePerBattle: true,
      rankLabel: 'Ouro',
      appliesZoneEffect: FieldLaneZoneEffect.shadow,
    ),
    FieldCardMetadata(
      cardId: 'sopro_vento',
      name: 'Sopro do Vento',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Feitiço',
      elementName: 'Vento',
      elementAssetPath: ElementAssets.vento,
      manaCost: 1,
      damageText: '1d6',
      lifeText: '—',
      effectTitle: 'Rajada Veloz',
      effectDescription:
          'Move uma carta aliada para uma faixa adjacente e compra 1 carta ao retornar do Ciclo.',
      synergyTags: ['Vento', 'Mobilidade'],
      cycleTurns: 1,
      isOnePerBattle: false,
      rankLabel: 'Bronze',
      appliesZoneEffect: FieldLaneZoneEffect.wet,
    ),
    FieldCardMetadata(
      cardId: 'coroa_real',
      name: 'Coroa Real',
      frontAssetPath: ICardMetadataCacheService.fallbackFrontAsset,
      backAssetPath: ICardMetadataCacheService.fallbackBackAsset,
      typeLabel: 'Relíquia',
      elementName: 'Primordial',
      elementAssetPath: ElementAssets.primordial,
      manaCost: 4,
      damageText: '2d6',
      lifeText: '8',
      effectTitle: 'Decreto do Rei Mágico',
      effectDescription:
          'Concede +1 Dano Global e +1 Defesa Global durante toda a partida enquanto estiver na fila 1vB.',
      synergyTags: ['Primordial', '1vB', 'Aura'],
      cycleTurns: 5,
      isOnePerBattle: true,
      rankLabel: 'Real',
    ),
  ];
}
