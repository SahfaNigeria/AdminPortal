import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'app_text.dart';
import 'custom_app_button.dart';
import 'custom_responsive_builder.dart';

/// A modern, reusable empty-state design system component for the Admin Portal.
///
/// Automatically adapts to light/dark themes, responsive containers, cards, tables,
/// lists, and full-page layouts.
class EmptyStateWidget extends StatelessWidget {
  /// Required description message explaining why there is no data.
  final String message;

  /// Required Font Awesome icon representing the empty state.
  final FaIconData icon;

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

  /// Optional custom icon color. Defaults to the theme's primary color.
  final Color? iconColor;

  /// Optional custom icon background tint.
  final Color? iconBackgroundColor;

  /// Optional custom icon size.
  final double? iconSize;

  /// Optional border outline for the container card.
  final BoxBorder? border;

  /// Optional border radius for the container card.
  final BorderRadiusGeometry? borderRadius;

  /// Maximum width for the state content.
  final double? maxWidth;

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
    this.maxWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final effectiveIconColor = iconColor ?? colorScheme.primary;
    final Color effectiveIconBg = iconBackgroundColor ??
        effectiveIconColor.withValues(alpha: isDark ? 0.15 : 0.08);
    final effectiveIconSize = iconSize ?? (compact ? 22.0 : 34.0);
    final iconContainerPadding = compact ? 12.0 : 20.0;
    final primaryTextColor = colorScheme.onSurface;
    final secondaryTextColor =
        colorScheme.onSurface.withValues(alpha: isDark ? 0.72 : 0.68);

    return CustomResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isNarrow = sizingInfo.screenSize.width < 380;
        final effectiveMaxWidth =
            maxWidth ?? (compact ? (isNarrow ? 320.0 : 360.0) : 560.0);
        final effectivePadding = padding ??
            EdgeInsets.symmetric(
              vertical: compact ? 16 : (isNarrow ? 24 : 32),
              horizontal: compact ? 16 : (isNarrow ? 16 : 28),
            );
        final effectiveBackgroundColor =
            backgroundColor ?? (compact ? null : colorScheme.surface);
        final effectiveBorder = border ??
            (compact
                ? null
                : Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.28),
                  ));

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
            child: Container(
              width: compact ? null : double.infinity,
              padding: effectivePadding,
              decoration: effectiveBackgroundColor == null &&
                      effectiveBorder == null
                  ? null
                  : BoxDecoration(
                      color: effectiveBackgroundColor,
                      border: effectiveBorder,
                      borderRadius:
                          borderRadius ?? BorderRadius.circular(20),
                      boxShadow: compact
                          ? null
                          : [
                              BoxShadow(
                                color: theme.shadowColor.withValues(
                                  alpha: isDark ? 0.12 : 0.04,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(iconContainerPadding),
                    decoration: BoxDecoration(
                      color: effectiveIconBg,
                      borderRadius: BorderRadius.circular(compact ? 18 : 24),
                      border: Border.all(
                        color: effectiveIconColor.withValues(alpha: 0.18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: effectiveIconColor.withValues(alpha: 0.07),
                          blurRadius: 18,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ExcludeSemantics(
                      child: FaIcon(
                        icon,
                        size: effectiveIconSize,
                        color: effectiveIconColor,
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 18),
                  if (title != null && title!.isNotEmpty) ...[
                    AppText(
                      text: title!,
                      size: compact ? 14 : 18,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                    SizedBox(height: compact ? 4 : 6),
                    AppText(
                      text: message,
                      size: compact ? 12 : 13.5,
                      fontWeight: FontWeight.w400,
                      color: secondaryTextColor,
                      textAlign: TextAlign.center,
                      maxLines: 4,
                    ),
                  ] else
                    AppText(
                      text: message,
                      size: compact ? 13 : 16,
                      fontWeight:
                          compact ? FontWeight.w500 : FontWeight.w600,
                      color: compact ? secondaryTextColor : primaryTextColor,
                      textAlign: TextAlign.center,
                      maxLines: 4,
                    ),
                  if (actionLabel != null &&
                      actionLabel!.isNotEmpty &&
                      onAction != null) ...[
                    SizedBox(height: compact ? 12 : 20),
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
          ),
        );
      },
    );
  }
}
