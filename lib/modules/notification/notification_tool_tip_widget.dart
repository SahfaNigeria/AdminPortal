import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../shared/widgets/empty_state_widget.dart';
import '../../shared/widgets/app_text.dart';
import '../../shared/widgets/custom_circular_progress_indicator.dart';
import 'notification_tool_tip_widget_controller.dart';

class NotificationToolTipWidget
    extends GetView<NotificationToolTipWidgetController> {
  final VoidCallback? onClose;

  const NotificationToolTipWidget({
    Key? key,
    this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: 340,
        constraints: const BoxConstraints(maxHeight: 400),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                children: [
                  const AppText(
                    text: 'Notifications',
                    size: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Obx(() {
                    final unread = controller.unreadCount;
                    if (unread == 0) return const SizedBox.shrink();

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: AppText(
                        text: '$unread New',
                        size: 10.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    );
                  }),
                  const Spacer(),
                  Obx(() {
                    if (controller.unreadCount == 0) {
                      return const SizedBox.shrink();
                    }

                    return InkWell(
                      onTap: controller.markAllAsRead,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: AppText(
                          text: 'Mark all read',
                          size: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Obx(
                () => Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final label in const [
                      'All',
                      'Unread',
                      'Read',
                      'Emergency',
                      'Registrations',
                      'Approvals',
                    ])
                      InkWell(
                        onTap: () => controller.setFilter(label),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: controller.filter.value == label
                                ? AppColors.primary
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: AppText(
                            text: label,
                            size: 9.5,
                            color: controller.filter.value == label
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Notifications List
            Flexible(
              child: SingleChildScrollView(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const SizedBox(
                      height: 180,
                      child: Center(
                        child: CustomCircularProgressIndicator(
                          height: 24,
                          width: 24,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }
                  if (controller.loadError.value != null) {
                    return SizedBox(
                      height: 180,
                      child: Center(
                        child: AppText(
                          text: controller.loadError.value!,
                          color: AppColors.textSecondary,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  if (controller.filteredNotifications.isEmpty) {
                    final filter = controller.filter.value;
                    final hasFilter = filter != 'All';
                    return SizedBox(
                      height: 180,
                      child: EmptyStateWidget(
                        title: hasFilter
                            ? 'No Matching Notifications'
                            : 'No Notifications Yet',
                        message: hasFilter
                            ? 'No notifications match the "$filter" filter.'
                            : 'New notifications will appear here when available.',
                        icon: hasFilter
                            ? FontAwesomeIcons.magnifyingGlass
                            : FontAwesomeIcons.bell,
                        compact: true,
                      ),
                    );
                  }
                  return Column(
                    children: controller.filteredNotifications.map((item) {
                      return InkWell(
                        onTap: () => controller.openNotification(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: !item.isRead
                                ? AppColors.primary.withValues(alpha: 0.03)
                                : Colors.white,
                            border: const Border(
                              bottom: BorderSide(
                                color: Color(0xFFF3F4F6),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Icon Avatar
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: item.priority == 'emergency'
                                      ? const Color(0xFFFEF2F2)
                                      : AppColors.primary
                                          .withValues(alpha: 0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: FaIcon(
                                    item.priority == 'emergency'
                                        ? FontAwesomeIcons.triangleExclamation
                                        : item.category == 'approval'
                                            ? FontAwesomeIcons.circleCheck
                                            : FontAwesomeIcons.userPlus,
                                    size: 15,
                                    color: item.priority == 'emergency'
                                        ? const Color(0xFFB91C1C)
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Notification Text Content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: AppText(
                                            text: item.title,
                                            size: 12.5,
                                            fontWeight: !item.isRead
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                            color: AppColors.textPrimary,
                                            maxLines: 1,
                                            textOverflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        AppText(
                                          text: item.createdAt == null
                                              ? ''
                                              : '${item.createdAt!.hour.toString().padLeft(2, '0')}:${item.createdAt!.minute.toString().padLeft(2, '0')}',
                                          size: 10.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    AppText(
                                      text: item.body,
                                      size: 11.5,
                                      color: AppColors.textSecondary,
                                      maxLines: 2,
                                      textOverflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              // Unread Indicator Dot
                              if (!item.isRead) ...[
                                const SizedBox(width: 8),
                                Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ),
            ),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            // Footer Row
            InkWell(
              onTap: onClose,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      text: 'Close panel',
                      size: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 4),
                    FaIcon(
                      FontAwesomeIcons.angleRight,
                      size: 11,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
