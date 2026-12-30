import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/screens/report/services/report_service.dart';

/// Tile individual selecionável de motivo de reporte.
class ReportReasonTile extends StatefulWidget {
  final ReportReason reason;
  final bool isSelected;
  final VoidCallback onTap;

  const ReportReasonTile({
    super.key,
    required this.reason,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<ReportReasonTile> createState() => _ReportReasonTileState();
}

class _ReportReasonTileState extends State<ReportReasonTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? const Color(0x44FF6B81)
                : const Color(0xFF2E2059),
            borderRadius: AppRadius.sharpBorder,
            border: Border.all(
              color: widget.isSelected
                  ? const Color(0xFFFFA8B5)
                  : Colors.white.withValues(alpha: _isHovered ? 0.38 : 0.20),
              width: widget.isSelected ? AppStroke.bubble : AppStroke.hairline,
            ),
            boxShadow: widget.isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x33FF6B81),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.reason.icon,
                size: 18.r,
                color: widget.isSelected
                    ? const Color(0xFFFFE169)
                    : const Color(0xFFB8A6E8),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  widget.reason.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 12.5,
                    color: const Color(0xFFFFF9EE),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
