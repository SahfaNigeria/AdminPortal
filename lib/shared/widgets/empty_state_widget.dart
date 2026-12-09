import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import 'app_text.dart';
import 'custom_app_button.dart';

/// A modern, reusable empty-state design system component for the Admin Portal.
///
/// Automatically adapts to light/dark themes, responsive containers, cards, tables,
/// lists, and full-page layouts.
class EmptyStateWidget extends StatelessWidget {
  /// Required description message explaining why there is no data.
  final String message;

  /// Required Font Awesome icon or IconData representing the empty state.
  final dynamic icon;

  /// Optional heading title for prominent empty states (e.g. "No Users Found").
  final String? title;

  /// Optional label for the primary action button (e.g. "Clear filters", "Retry").
  final String? actionLabel;

  /// Optional callback executed when the primary action button is pressed.
  final VoidCallback? onAction;

  /// Whether to render in a compact layout suitable for small cards, tooltips,
  /// table cells, or inline popovers. Defaults to `false`.
  final bool compact;

  /// Optional custom padding. Defaults to balanced responsive padding.
  final EdgeInsetsGeometry? padding;

  /// Optional custom background color for the container card.
  final Color? backgroundColor;

  /// Optional custom icon color. Defaults to [AppColors.primary].
  final Color? iconColor;

  /// Optional custom icon background tint.
  final Color? iconBackgroundColor;

  /// Optional custom icon size.
  final double? iconSize;

  /// Optional border outline for the container card.
  final BoxBorder? border;

  /// Optional border radius for the container card.
  final BorderRadiusGeometry? borderRadius;

  const EmptyStateWidget({
    Key? key,
    required this.message,
    required this.icon,
    this.title,
    this.actionLabel,
    this.onAction,
    this.compact = false,
    this.padding,
    this.backgroundColor,
    this.iconColor,
    this.iconBackgroundColor,
    this.iconSize,
    this.border,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color effectiveIconColor = iconColor ?? AppColors.primary;
    final Color effectiveIconBg = iconBackgroundColor ??
        effectiveIconColor.withValues(alpha: isDark ? 0.15 : 0.08);

    final Color primaryTextColor = isDark ? Colors.white : AppColors.textPrimary;
    final Color secondaryTextColor =
        isDark ? Colors.white70 : AppColors.textSecondary;

    final double effectiveIconSize = iconSize ?? (compact ? 22.0 : 34.0);
    final double iconContainerPadding = compact ? 12.0 : 20.0;

    return Center(
      child: Container(
        padding: padding ??
            EdgeInsets.symmetric(
              vertical: compact ? 16.0 : 32.0,
              horizontal: compact ? 16.0 : 28.0,
            ),
        decoration: backgroundColor != null || border != null
            ? BoxDecoration(
                color: backgroundColor,
                border: border,
                borderRadius: borderRadius ?? BorderRadius.circular(16),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Styled Icon Container with dual ring treatment
            Container(
              padding: EdgeInsets.all(iconContainerPadding),
              decoration: BoxDecoration(
                color: effectiveIconBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: effectiveIconColor.withValues(alpha: 0.18),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: effectiveIconColor.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: icon is FaIconData
                  ? FaIcon(
                      icon as FaIconData,
                      size: effectiveIconSize,
                      color: effectiveIconColor,
                    )
                  : Icon(
                      icon,
                      size: effectiveIconSize,
                      color: effectiveIconColor,
                    ),
            ),
            SizedBox(height: compact ? 12.0 : 18.0),

            // Optional Prominent Title
            if (title != null && title!.isNotEmpty) ...[
              AppText(
                text: title!,
                size: compact ? 14.0 : 18.0,
                fontWeight: FontWeight.bold,
                color: primaryTextColor,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
              SizedBox(height: compact ? 4.0 : 6.0),
              AppText(
                text: message,
                size: compact ? 12.0 : 13.5,
                fontWeight: FontWeight.w400,
                color: secondaryTextColor,
                textAlign: TextAlign.center,
                maxLines: 4,
              ),
            ] else ...[
              // Standard Message
              AppText(
                text: message,
                size: compact ? 13.0 : 16.0,
                fontWeight: compact ? FontWeight.w500 : FontWeight.w600,
                color: compact ? secondaryTextColor : primaryTextColor,
                textAlign: TextAlign.center,
                maxLines: 4,
              ),
            ],

            // Optional Action Button
            if (actionLabel != null &&
                actionLabel!.isNotEmpty &&
                onAction != null) ...[
              SizedBox(height: compact ? 12.0 : 20.0),
              IntrinsicWidth(
                child: CustomAppButton(
                  onTap: onAction,
                  title: actionLabel,
                  color: effectiveIconColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
