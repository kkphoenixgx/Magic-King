import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magic_king/core/theme/app_theme.dart';
import 'package:magic_king/widgets/starry_switch.dart';

/// Item compacto de configuração com título, subtítulo opcional e [StarrySwitch].
class ToggleSettingTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const ToggleSettingTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: subtitle == null ? 38.r : 44.r,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF181033),
        borderRadius: AppRadius.sharpBorder,
        border: Border.all(
          color: const Color(0xFF39286B),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uiBold(
                    size: 12,
                    color: subtitle == null
                        ? const Color(0xFFD7CAF5)
                        : const Color(0xFFFFF9EE),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.uiBody(
                      size: 9.5,
                      color: const Color(0xFFB8A6E8),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          StarrySwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
