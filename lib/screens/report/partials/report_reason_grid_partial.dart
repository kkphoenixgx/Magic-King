import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/screens/report/components/report_reason_tile.dart';
import 'package:magic_king/screens/report/services/report_service.dart';

/// Partial da grade 2×3 de motivos selecionáveis na tela de Report.
class ReportReasonGridPartial extends StatelessWidget {
  final Set<ReportReason> selectedReasons;
  final ValueChanged<ReportReason> onReasonToggled;

  const ReportReasonGridPartial({
    super.key,
    required this.selectedReasons,
    required this.onReasonToggled,
  });

  @override
  Widget build(BuildContext context) {
    final firstRow = ReportReason.values.take(3).toList();
    final secondRow = ReportReason.values.skip(3).take(3).toList();

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < firstRow.length; i++) ...[
                Expanded(
                  child: ReportReasonTile(
                    reason: firstRow[i],
                    isSelected: selectedReasons.contains(firstRow[i]),
                    onTap: () => onReasonToggled(firstRow[i]),
                  ),
                ),
                if (i < firstRow.length - 1) SizedBox(width: 10.w),
              ],
            ],
          ),
        ),
        SizedBox(height: 10.r),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < secondRow.length; i++) ...[
                Expanded(
                  child: ReportReasonTile(
                    reason: secondRow[i],
                    isSelected: selectedReasons.contains(secondRow[i]),
                    onTap: () => onReasonToggled(secondRow[i]),
                  ),
                ),
                if (i < secondRow.length - 1) SizedBox(width: 10.w),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
