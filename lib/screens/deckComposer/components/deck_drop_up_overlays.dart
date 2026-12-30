import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/app_icons.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/deckComposer/services/deck_composer_service.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';

/// Superfície compartilhada dos painéis Drop-Up (abertura para cima acima da
/// barra inferior do catálogo central).
class _DropUpSurface extends StatelessWidget {
  final double width;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _DropUpSurface({
    required this.width,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width.w,
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xEB231747), Color(0xF2160E2E)],
        ),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: const Color(0x55FFFFFF),
          width: 1.1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: child,
    )
        .animate()
        .fadeIn(duration: 150.ms)
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic);
  }
}

/// Drop-Up `CARD TYPE` com os 7 tipos oficiais de carta do Magic King.
class CardTypeDropUpPanel extends StatelessWidget {
  final DeckCardType? selectedType;
  final ValueChanged<DeckCardType?> onSelectType;

  const CardTypeDropUpPanel({
    super.key,
    required this.selectedType,
    required this.onSelectType,
  });

  @override
  Widget build(BuildContext context) {
    return _DropUpSurface(
      width: 172,
      padding: EdgeInsets.all(6.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < DeckCardType.values.length; i++) ...[
            _SelectableDropUpRow(
              label: DeckCardType.values[i].label,
              isSelected: selectedType == DeckCardType.values[i],
              onTap: () => onSelectType(DeckCardType.values[i]),
            ),
            if (i < DeckCardType.values.length - 1) SizedBox(height: 3.r),
          ],
        ],
      ),
    );
  }
}

/// Drop-Up `Elemento` em duas colunas exibindo todos os 19 elementos com
/// emblemas artesanais Excalidraw fiéis ao projeto.
class ElementDropUpPanel extends StatelessWidget {
  final String? selectedElement;
  final ValueChanged<String?> onSelectElement;

  const ElementDropUpPanel({
    super.key,
    required this.selectedElement,
    required this.onSelectElement,
  });

  @override
  Widget build(BuildContext context) {
    const all = DeckElementOption.all;
    final split = (all.length / 2).ceil();
    final colA = all.sublist(0, split);
    final colB = all.sublist(split);

    return _DropUpSurface(
      width: 264,
      padding: EdgeInsets.all(8.r),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 248.r),
        child: SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < colA.length; i++) ...[
                      _ElementChipRow(
                        option: colA[i],
                        isSelected: selectedElement == colA[i].name,
                        onTap: () => onSelectElement(colA[i].name),
                      ),
                      if (i < colA.length - 1) SizedBox(height: 3.r),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < colB.length; i++) ...[
                      _ElementChipRow(
                        option: colB[i],
                        isSelected: selectedElement == colB[i].name,
                        onTap: () => onSelectElement(colB[i].name),
                      ),
                      if (i < colB.length - 1) SizedBox(height: 3.r),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Drop-Up `EDITION` com estado animado de carregamento do servidor
/// (`Carregando... · Edições vindas do servidor`) que resolve na lista oficial.
class EditionDropUpPanel extends StatefulWidget {
  final bool isLoading;
  final List<String> editions;
  final String? selectedEdition;
  final ValueChanged<String?> onSelectEdition;

  const EditionDropUpPanel({
    super.key,
    required this.isLoading,
    required this.editions,
    required this.selectedEdition,
    required this.onSelectEdition,
  });

  @override
  State<EditionDropUpPanel> createState() => _EditionDropUpPanelState();
}

class _EditionDropUpPanelState extends State<EditionDropUpPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading || widget.editions.isEmpty) {
      return _DropUpSurface(
        width: 176,
        padding: EdgeInsets.all(12.r),
        child: SizedBox(
          height: 94.r,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _spinController,
                child: Icon(
                  AppIcons.loader,
                  size: 24.r,
                  color: const Color(0xFFDF9EFF),
                ),
              ),
              SizedBox(height: 8.r),
              Text(
                'Carregando...',
                style: AppTypography.uiBold(
                  size: 10.5,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 2.r),
              Text(
                'Edições vindas do servidor',
                textAlign: TextAlign.center,
                style: AppTypography.uiBody(
                  size: 9,
                  color: const Color(0xFFB8A6E8),
                ).copyWith(height: 1.15),
              ),
            ],
          ),
        ),
      );
    }

    return _DropUpSurface(
      width: 176,
      padding: EdgeInsets.all(6.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.editions.length; i++) ...[
            _SelectableDropUpRow(
              label: widget.editions[i],
              isSelected: widget.selectedEdition == widget.editions[i],
              onTap: () => widget.onSelectEdition(widget.editions[i]),
            ),
            if (i < widget.editions.length - 1) SizedBox(height: 3.r),
          ],
        ],
      ),
    );
  }
}

class _SelectableDropUpRow extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectableDropUpRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 25.r,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            color: isSelected ? null : const Color(0x882E2059),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCCB80E84), Color(0xD98F0365)],
                  )
                : null,
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(
              color: isSelected
                  ? const Color(0xDDFFFFFF)
                  : const Color(0x1FFFFFFF),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isSelected
                      ? AppTypography.uiBold(size: 10, color: Colors.white)
                      : AppTypography.uiBody(
                          size: 10,
                          color: Colors.white,
                        ).copyWith(height: 1.0),
                ),
              ),
              if (isSelected) ...[
                SizedBox(width: 4.w),
                Icon(AppIcons.check, size: 11.r, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ElementChipRow extends StatelessWidget {
  final DeckElementOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _ElementChipRow({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 22.r,
          padding: EdgeInsets.symmetric(horizontal: 7.w),
          decoration: BoxDecoration(
            color: isSelected
                ? option.dotColor.withValues(alpha: 0.27)
                : const Color(0x802E2059),
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(
              color: isSelected
                  ? option.dotColor.withValues(alpha: 0.85)
                  : const Color(0x1FFFFFFF),
              width: AppStroke.hairline,
            ),
          ),
          child: Row(
            children: [
              ElementMedallionBadge(
                assetPath: option.assetPath,
                size: 15,
                showGlow: isSelected,
                glowColor: option.dotColor.withValues(alpha: 0.65),
                borderWidth: 1.0,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  option.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isSelected
                      ? AppTypography.uiBold(size: 9.5, color: Colors.white)
                      : AppTypography.uiBody(
                          size: 9.5,
                          color: Colors.white,
                        ).copyWith(height: 1.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
