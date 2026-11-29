import 'package:material_ui/material_ui.dart';
import 'package:tooltip_card/tooltip_card.dart';

import '../../modules/notification/notification_tool_tip_widget.dart';

class CustomTooltipCardBuilder extends StatelessWidget {
  final Widget child;
  final Widget Function(BuildContext context, VoidCallback close)? builder;
  final TooltipCardPlacementSide placementSide;
  final Set<WhenContentVisible>? triggerMode;
  final double maxWidth;
  final double maxHeight;
  final double elevation;
  final bool beakEnabled;
  final Color barrierColor;

  const CustomTooltipCardBuilder({
    Key? key,
    required this.child,
    this.builder,
    this.placementSide = TooltipCardPlacementSide.bottom,
    this.triggerMode = const {WhenContentVisible.pressButton},
    this.maxWidth = 340,
    this.maxHeight = 400,
    this.elevation = 0,
    this.beakEnabled = true,
    this.barrierColor = Colors.transparent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TooltipCard.builder(
      placementSide: placementSide,
      triggerMode: triggerMode,
      flyoutBackgroundColor: Colors.white,
      elevation: elevation,
      barrierColor: barrierColor,
      modalBarrierEnabled: false,
      borderRadius: BorderRadius.circular(16),
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
      ),
      beakEnabled: beakEnabled,
      builder: (context, close) {
        if (builder != null) {
          return builder!(context, close);
        }
        return NotificationToolTipWidget(onClose: close);
      },
      child: IgnorePointer(
        child: child,
      ),
    );
  }
}
