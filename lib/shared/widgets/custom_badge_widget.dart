import 'package:badges/badges.dart' as badges;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';

class CustomBadgeWidget extends StatelessWidget {
  final Widget child;
  final String? count;
  final bool showBadge;
  final Color? badgeColor;
  final Color? textColor;
  final badges.BadgePosition? position;

  const CustomBadgeWidget({
    Key? key,
    required this.child,
    this.count,
    this.showBadge = true,
    this.badgeColor,
    this.textColor,
    this.position,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!showBadge) return child;

    final Color effectiveBadgeColor = badgeColor ?? AppColors.primary;
    final Color effectiveTextColor = textColor ?? Colors.white;

    return badges.Badge(
      showBadge: showBadge,
      position: position ?? badges.BadgePosition.topEnd(top: -6, end: -6),
      badgeAnimation: const badges.BadgeAnimation.scale(
        animationDuration: Duration(milliseconds: 200),
      ),
      badgeStyle: badges.BadgeStyle(
        badgeColor: effectiveBadgeColor,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        borderRadius: BorderRadius.circular(10),
        elevation: 0,
      ),
      badgeContent: count != null && count!.isNotEmpty
          ? Text(
              count!,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: effectiveTextColor,
              ),
            )
          : null,
      child: child,
    );
  }
}
