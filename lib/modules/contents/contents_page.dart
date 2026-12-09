import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/modules/contents/content_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/content_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/cached_network_image_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_circular_progress_indicator.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_expandable_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_responsive_builder.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_search_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/dash_board_section_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/empty_state_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/responsive_arrangement_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/statistics_card_widget.dart';
import 'package:material_ui/material_ui.dart';

/// App Theme Toggle Switch strictly following AppColors.primary
class AppThemeSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AppThemeSwitch({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value ? AppColors.primary : Colors.grey.shade300,
          border: Border.all(
            color: value ? AppColors.primary : Colors.grey.shade400,
            width: 1.0,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ContentsPage extends GetView<ContentController> {
  const ContentsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomResponsiveBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.isMobile;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),

            // Overview Statistics Section
            DashBoardSectionWidget(
              title: "Content Overview",
              subtitle: "Overview of platform learning resources and statistics",
              icon: FontAwesomeIcons.bookOpen,
              child: Obx(() {
                return ResponsiveArrangementWidget(
                  spacing: 16,
                  children: [
                    StatisticsCardWidget(
                      title: "Total Contents",
                      subtitle: "All registered items",
                      value: controller.totalCount,
                      icon: FontAwesomeIcons.layerGroup,
                      accentColor: AppColors.primary,
                      onTap: () => controller.selectedStatusFilter.value = 'All',
                    ),
                    StatisticsCardWidget(
                      title: "Active Items",
                      subtitle: "Published to users",
                      value: controller.activeCount,
                      icon: FontAwesomeIcons.circleCheck,
                      accentColor: const Color(0xFF10B981),
                      onTap: () => controller.selectedStatusFilter.value = 'Active',
                    ),
                    StatisticsCardWidget(
                      title: "Inactive Items",
                      subtitle: "Drafts or hidden",
                      value: controller.inactiveCount,
                      icon: FontAwesomeIcons.circlePause,
                      accentColor: const Color(0xFFF59E0B),
                      onTap: () => controller.selectedStatusFilter.value = 'Inactive',
                    ),
                    StatisticsCardWidget(
                      title: "Modules",
                      subtitle: "Active categories",
                      value: controller.availableModules.length - 1 < 0
                          ? 0
                          : controller.availableModules.length - 1,
                      icon: FontAwesomeIcons.cubes,
                      accentColor: const Color(0xFF6366F1),
                    ),
                  ],
                );
              }),
            ),

            const SizedBox(height: 24),

            // Content Management & Items Section
            DashBoardSectionWidget(
              title: "Content Management",
              subtitle: "Search, filter, preview, and manage content resources",
              icon: FontAwesomeIcons.sliders,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Search & Add Content Row
                  if (isMobile) ...[
                    CustomSearchTextField(
                      fieldTitle: "Content (title, paragraph, module...)",
                      controller: controller.searchController,
                      onChanged: (val) => controller.searchQuery.value = val,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: CustomAppButton(
                        color: AppColors.primary,
                        onTap: () => _openAddEditDialog(context),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.plus,
                              size: 16,
                              color: AppColors.surface,
                            ),
                            SizedBox(width: 8),
                            AppText(
                              text: "Add Content",
                              color: AppColors.surface,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomSearchTextField(
                            fieldTitle: "Content (title, paragraph, module...)",
                            controller: controller.searchController,
                            onChanged: (val) => controller.searchQuery.value = val,
                          ),
                        ),
                        const SizedBox(width: 12),
                        CustomAppButton(
                          color: AppColors.primary,
                          onTap: () => _openAddEditDialog(context),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FaIcon(
                                FontAwesomeIcons.plus,
                                size: 16,
                                color: AppColors.surface,
                              ),
                              SizedBox(width: 8),
                              AppText(
                                text: "Add Content",
                                color: AppColors.surface,
                                size: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Filter Dropdowns
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Obx(() {
                        return _buildDropdownFilter(
                          label: 'Module',
                          value: controller.selectedModuleFilter.value,
                          items: controller.availableModules,
                          icon: FontAwesomeIcons.cubes,
                          onChanged: (val) {
                            if (val != null) {
                              controller.selectedModuleFilter.value = val;
                            }
                          },
                        );
                      }),
                      Obx(() {
                        return _buildDropdownFilter(
                          label: 'Type',
                          value: controller.selectedTypeFilter.value,
                          items: controller.availableTypes,
                          icon: FontAwesomeIcons.tags,
                          onChanged: (val) {
                            if (val != null) {
                              controller.selectedTypeFilter.value = val;
                            }
                          },
                        );
                      }),
                      Obx(() {
                        return _buildDropdownFilter(
                          label: 'Status',
                          value: controller.selectedStatusFilter.value,
                          items: const ['All', 'Active', 'Inactive'],
                          icon: FontAwesomeIcons.filter,
                          onChanged: (val) {
                            if (val != null) {
                              controller.selectedStatusFilter.value = val;
                            }
                          },
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 14),

                  // Preview Language Selector Bar
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.language_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 6),
                          AppText(
                            text: 'Preview Language:',
                            size: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                      Obx(() {
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: controller.supportedLanguages.map((lang) {
                            final isSelected =
                                controller.selectedPreviewLanguage.value == lang;
                            return InkWell(
                              onTap: () {
                                controller.selectedPreviewLanguage.value = lang;
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : Colors.grey.shade300,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.25),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: AppText(
                                  text: controller.languageNames[lang] ?? lang,
                                  size: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 20),

                  // Main Contents List inside DashBoardSectionWidget
                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CustomCircularProgressIndicator(
                            height: 36,
                            width: 36,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }

                    final loadError = controller.loadError.value;
                    if (loadError != null) {
                      final colorScheme = Theme.of(context).colorScheme;
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FaIcon(
                              FontAwesomeIcons.circleExclamation,
                              color: colorScheme.error,
                              size: 26,
                            ),
                            const SizedBox(height: 12),
                            AppText(
                              text: loadError,
                              color: colorScheme.error,
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: controller.retryLoading,
                              child: AppText(
                                text: 'Try again',
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final list = controller.filteredContents;
                    final currentPreviewLang =
                        controller.selectedPreviewLanguage.value;

                    if (list.isEmpty) {
                      final hasFilters =
                          controller.searchQuery.value.trim().isNotEmpty ||
                              controller.selectedModuleFilter.value != 'All' ||
                              controller.selectedTypeFilter.value != 'All' ||
                              controller.selectedStatusFilter.value != 'All';
                      return EmptyStateWidget(
                        title: hasFilters
                            ? 'No Matching Content'
                            : 'No Content Available Yet',
                        message: hasFilters
                            ? 'No content matches your current search or filters.'
                            : 'Published guidance and resources will appear here.',
                        icon: FontAwesomeIcons.bookOpenReader,
                        actionLabel: hasFilters ? 'Reset Filters' : null,
                        onAction: hasFilters
                            ? () {
                                controller.searchController.clear();
                                controller.searchQuery.value = '';
                                controller.selectedModuleFilter.value = 'All';
                                controller.selectedTypeFilter.value = 'All';
                                controller.selectedStatusFilter.value = 'All';
                              }
                            : null,
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final content = list[index];
                        return _ContentExpandableTile(
                          key: ValueKey("content-${content.id}-$currentPreviewLang"),
                          content: content,
                          previewLang: currentPreviewLang,
                          languageNames: controller.languageNames,
                          onEdit: () => _openAddEditDialog(context, content: content),
                          onToggleActive: () => controller.toggleActiveStatus(content),
                          onDelete: () => controller.deleteContent(content, context),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        );
      },
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required FaIconData icon,
  }) {
    final bool isSelected = value != 'All';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.08)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? AppColors.primary
              : AppColors.border.withValues(alpha: 0.8),
          width: isSelected ? 1.5 : 1.0,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(
            icon,
            size: 13,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          AppText(
            text: '$label: ',
            size: 12.5,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isDense: true,
              icon: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: FaIcon(
                  FontAwesomeIcons.chevronDown,
                  size: 11,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
              ),
              dropdownColor: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              elevation: 4,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
              onChanged: onChanged,
              items: items.map((item) {
                final isCurrent = item == value;
                return DropdownMenuItem<String>(
                  value: item,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        text: item,
                        size: 13,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCurrent
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  void _openAddEditDialog(BuildContext context, {ContentModel? content}) {
    if (content == null) {
      controller.resetForm();
    } else {
      controller.populateForm(content);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _AddEditContentDialog(controller: controller),
    );
  }
}

/// Modern Expandable Card for a Content Item
class _ContentExpandableTile extends StatelessWidget {
  final ContentModel content;
  final String previewLang;
  final Map<String, String> languageNames;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _ContentExpandableTile({
    Key? key,
    required this.content,
    required this.previewLang,
    required this.languageNames,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final langTitle = content.title[previewLang]?.trim() ?? '';
    final langFirst = content.firstParagraph[previewLang]?.trim() ?? '';
    final langSec = content.secParagraph[previewLang]?.trim() ?? '';
    final langThird = content.thirdParagraph[previewLang]?.trim() ?? '';
    final langTime = content.timeText[previewLang]?.trim() ?? '';

    final bool isTranslated = langTitle.isNotEmpty || langFirst.isNotEmpty;
    final String fallbackTitle = content.getTitle('en');
    final String displayTitle = langTitle.isNotEmpty
        ? langTitle
        : (fallbackTitle.isNotEmpty
            ? fallbackTitle
            : 'Untranslated Content');
    final String langLabel =
        languageNames[previewLang] ?? previewLang.toUpperCase();
    final langs = content.configuredLanguages;

    return CustomExpandableTileWidget(
      margin: const EdgeInsets.symmetric(vertical: 6),
      backgroundColor: Colors.white,
      borderRadius: BorderRadius.circular(16),
      borderColor: AppColors.border.withValues(alpha: 0.3),
      expandedBorderColor: AppColors.primary.withValues(alpha: 0.4),
      showDivider: true,
      headerPadding: const EdgeInsets.all(16),
      contentPadding: const EdgeInsets.all(20),
      leading: content.imageUrl.isNotEmpty
          ? Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: CachedNetworkImageWidget(
                imageUrl: content.imageUrl,
                borderRadius: BorderRadius.circular(12),
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            )
          : Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: FaIcon(
                  FontAwesomeIcons.bookOpen,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
      titleWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  text: displayTitle,
                  size: 15,
                  fontWeight: FontWeight.bold,
                  color: isTranslated
                      ? AppColors.textPrimary
                      : Colors.amber.shade900,
                  maxLines: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildBadge(
                text: 'Order #${content.displayOrder}',
                bgColor: AppColors.primary.withValues(alpha: 0.1),
                textColor: AppColors.primary,
              ),
              if (!isTranslated)
                _buildBadge(
                  text: 'Missing $langLabel',
                  bgColor: Colors.amber.shade100,
                  textColor: Colors.amber.shade900,
                ),
              if (content.module.isNotEmpty)
                _buildBadge(
                  text: content.module,
                  bgColor: const Color(0xFFEEF2FF),
                  textColor: const Color(0xFF4F46E5),
                ),
              if (content.subType.isNotEmpty)
                _buildBadge(
                  text: content.subType,
                  bgColor: const Color(0xFFF0FDF4),
                  textColor: const Color(0xFF166534),
                ),
              if (content.type.isNotEmpty)
                _buildBadge(
                  text: content.type,
                  bgColor: const Color(0xFFFEF3C7),
                  textColor: const Color(0xFFB45309),
                ),
            ],
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                text: content.isActive ? 'Active' : 'Inactive',
                size: 11,
                fontWeight: FontWeight.w600,
                color: content.isActive
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              AppThemeSwitch(
                value: content.isActive,
                onChanged: (_) => onToggleActive(),
              ),
            ],
          ),
        ],
      ),
      expandedChild: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content Banner / Image if available
          if (content.imageUrl.isNotEmpty) ...[
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: CachedNetworkImageWidget(
                imageUrl: content.imageUrl,
                borderRadius: BorderRadius.circular(14),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Time duration indicator for selected preview language
          if (langTime.isNotEmpty || content.getTimeText('en').isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  AppText(
                    text:
                        'Duration ($langLabel): ${langTime.isNotEmpty ? langTime : "${content.getTimeText('en')} (EN fallback)"}',
                    size: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Paragraph 1
          _buildParagraphCard(
            title: 'First Paragraph ($langLabel)',
            content: langFirst.isNotEmpty
                ? langFirst
                : (content.getFirstParagraph('en').isNotEmpty
                    ? '${content.getFirstParagraph('en')}\n\n[Showing English fallback - missing $langLabel translation]'
                    : '[No description content available for $langLabel]'),
            accentColor:
                langFirst.isNotEmpty ? AppColors.primary : Colors.amber.shade900,
            isFallback: langFirst.isEmpty,
          ),
          const SizedBox(height: 10),

          // Paragraph 2
          if (langSec.isNotEmpty || content.getSecParagraph('en').isNotEmpty) ...[
            _buildParagraphCard(
              title: 'Second Paragraph ($langLabel)',
              content: langSec.isNotEmpty
                  ? langSec
                  : '${content.getSecParagraph('en')}\n\n[Showing English fallback - missing $langLabel translation]',
              accentColor:
                  langSec.isNotEmpty ? const Color(0xFF4F46E5) : Colors.amber.shade900,
              isFallback: langSec.isEmpty,
            ),
            const SizedBox(height: 10),
          ],

          // Paragraph 3
          if (langThird.isNotEmpty || content.getThirdParagraph('en').isNotEmpty) ...[
            _buildParagraphCard(
              title: 'Third Paragraph ($langLabel)',
              content: langThird.isNotEmpty
                  ? langThird
                  : '${content.getThirdParagraph('en')}\n\n[Showing English fallback - missing $langLabel translation]',
              accentColor:
                  langThird.isNotEmpty ? const Color(0xFF0EA5E9) : Colors.amber.shade900,
              isFallback: langThird.isEmpty,
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 8),

          // Available Language Translations Section (Responsive Wrap for Mobile)
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const AppText(
                text: 'Configured Translations:',
                size: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: ['en', 'fr', 'pt', 'sw'].map((langCode) {
                  final hasLang = langs.contains(langCode);
                  final isCurrentPreview = langCode == previewLang;
                  final langLabel = languageNames[langCode] ?? langCode.toUpperCase();

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrentPreview
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : (hasLang
                              ? const Color(0xFFDCFCE7)
                              : Colors.grey.shade100),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isCurrentPreview
                            ? AppColors.primary
                            : (hasLang
                                ? const Color(0xFF86EFAC)
                                : Colors.grey.shade300),
                        width: isCurrentPreview ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(
                          text: langLabel,
                          size: 11,
                          fontWeight: FontWeight.bold,
                          color: isCurrentPreview
                              ? AppColors.primary
                              : (hasLang
                                  ? const Color(0xFF15803D)
                                  : Colors.grey.shade500),
                        ),
                        if (hasLang) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.check_circle_rounded,
                            size: 12,
                            color: isCurrentPreview
                                ? AppColors.primary
                                : const Color(0xFF15803D),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 16),

          // Action Buttons Footer (Responsive Wrap for Mobile)
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CustomAppButton(
                onTap: onDelete,
                color: Colors.red.shade50,
                textColor: Colors.red.shade700,
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.trash,
                      size: 13,
                      color: Colors.red.shade700,
                    ),
                    const SizedBox(width: 8),
                    AppText(
                      text: "Delete",
                      size: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.red.shade700,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CustomAppButton(
                onTap: onEdit,
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.penToSquare,
                      size: 13,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8),
                    AppText(
                      text: "Edit Content",
                      size: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParagraphCard({
    required String title,
    required String content,
    required Color accentColor,
    bool isFallback = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isFallback
            ? Colors.amber.shade50.withValues(alpha: 0.5)
            : AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: isFallback ? Colors.amber.shade200 : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppText(
                text: title,
                size: 11,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
              if (isFallback) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: AppText(
                    text: 'Fallback',
                    size: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade900,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          AppText(
            text: content,
            size: 13,
            color: isFallback
                ? AppColors.textPrimary.withValues(alpha: 0.8)
                : AppColors.textPrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required String text,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: AppText(
        text: text,
        size: 11,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
  }
}

/// Modern Dialog to Add / Edit Content with Multi-Language Tabs
class _AddEditContentDialog extends StatelessWidget {
  final ContentController controller;

  const _AddEditContentDialog({Key? key, required this.controller})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        width: 800,
        constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dialog Header
            Row(
              children: [
                Obx(() {
                  final isEdit = controller.editingContent.value != null;
                  return Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: FaIcon(
                          isEdit
                              ? FontAwesomeIcons.penToSquare
                              : FontAwesomeIcons.plus,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            text: isEdit ? 'Edit Content' : 'Add New Content',
                            size: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(height: 2),
                          const AppText(
                            text:
                                'Manage title, descriptions, and language translations',
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ],
                  );
                }),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Scrollable Dialog Content Body
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Language Selection Bar Header
                    const AppText(
                      text:
                          'Language Translations (Select tab to edit language fields)',
                      size: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 10),

                    // Language Selector Tabs
                    Obx(() {
                      final currentLang =
                          controller.selectedFormLanguage.value;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.supportedLanguages.map((lang) {
                          final isSelected = currentLang == lang;
                          final isFilled = controller.isLanguageFilled(lang);

                          return InkWell(
                            onTap: () {
                              controller.selectedFormLanguage.value = lang;
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppText(
                                    text: controller.languageNames[lang] ?? lang,
                                    size: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    isFilled
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                    size: 14,
                                    color: isSelected
                                        ? Colors.white
                                        : (isFilled
                                            ? Colors.green
                                            : Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }),

                    const SizedBox(height: 16),

                    // Language Specific Form Inputs
                    Obx(() {
                      final lang = controller.selectedFormLanguage.value;
                      final langLabel = controller.languageNames[lang] ?? lang;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: 'Fields for: $langLabel',
                              size: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 12),

                            // Title
                            const AppText(
                              text: 'Title',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            AppTextField(
                              controller: controller.titleControllers[lang],
                              hintText: 'e.g. Learn about your baby: 36 weeks',
                              enabled: true,
                            ),

                            const SizedBox(height: 12),

                            // Time Text
                            const AppText(
                              text: 'Time Text (Optional)',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            AppTextField(
                              controller: controller.timeTextControllers[lang],
                              hintText: 'e.g. 36 weeks / 36 semaines',
                              enabled: true,
                            ),

                            const SizedBox(height: 12),

                            // Paragraph 1
                            const AppText(
                              text: 'First Paragraph',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              controller:
                                  controller.firstParagraphControllers[lang],
                              maxLines: 4,
                              minLines: 2,
                              decoration: InputDecoration(
                                hintText:
                                    'Enter first paragraph description...',
                                fillColor: AppColors.surface,
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      const BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Paragraph 2
                            const AppText(
                              text: 'Second Paragraph (Optional)',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              controller:
                                  controller.secParagraphControllers[lang],
                              maxLines: 3,
                              minLines: 2,
                              decoration: InputDecoration(
                                hintText: 'Enter second paragraph...',
                                fillColor: AppColors.surface,
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      const BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Paragraph 3
                            const AppText(
                              text: 'Third Paragraph (Optional)',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            TextFormField(
                              controller:
                                  controller.thirdParagraphControllers[lang],
                              maxLines: 3,
                              minLines: 2,
                              decoration: InputDecoration(
                                hintText: 'Enter third paragraph...',
                                fillColor: AppColors.surface,
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      const BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 24),

                    // Common Settings & Metadata Section
                    const AppText(
                      text: 'Common Settings & Metadata',
                      size: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 230,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                text: 'Module',
                                size: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(height: 4),
                              AppTextField(
                                controller: controller.moduleController,
                                hintText: 'e.g. mothers',
                                enabled: true,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 230,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                text: 'Sub Type',
                                size: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(height: 4),
                              AppTextField(
                                controller: controller.subTypeController,
                                hintText: 'e.g. baby_development',
                                enabled: true,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 230,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                text: 'Type',
                                size: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(height: 4),
                              AppTextField(
                                controller: controller.typeController,
                                hintText: 'e.g. educative',
                                enabled: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                text: 'Display Order',
                                size: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(height: 4),
                              AppTextField(
                                controller: controller.displayOrderController,
                                hintText: 'e.g. 9',
                                enabled: true,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              text: 'Status',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            Obx(() {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppThemeSwitch(
                                    value: controller.isActive.value,
                                    onChanged: (val) {
                                      controller.isActive.value = val;
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  AppText(
                                    text: controller.isActive.value
                                        ? 'Active'
                                        : 'Inactive',
                                    size: 12,
                                    fontWeight: FontWeight.bold,
                                    color: controller.isActive.value
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Content Image Picker & Firebase Upload Dropzone
                    const AppText(
                      text: 'Content Image',
                      size: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(height: 8),

                    Obx(() {
                      final pickedBytes = controller.selectedImageBytes.value;
                      final existingUrl =
                          controller.imageUrlController.text.trim();
                      final isUploading = controller.isUploadingImage.value;

                      final hasImage =
                          pickedBytes != null || existingUrl.isNotEmpty;

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: hasImage
                                ? AppColors.primary.withValues(alpha: 0.4)
                                : Colors.grey.shade300,
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (hasImage) ...[
                              Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  Container(
                                    height: 180,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: Colors.grey.shade200),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: pickedBytes != null
                                          ? Image.memory(
                                              pickedBytes,
                                              fit: BoxFit.cover,
                                            )
                                          : CachedNetworkImageWidget(
                                              imageUrl: existingUrl,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              fit: BoxFit.cover,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: InkWell(
                                      onTap: () =>
                                          controller.removeSelectedImage(),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomAppButton(
                                    onTap: () => controller.pickContentImage(),
                                    color: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    textColor: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        FaIcon(
                                          FontAwesomeIcons.arrowUpFromBracket,
                                          size: 13,
                                          color: AppColors.primary,
                                        ),
                                        SizedBox(width: 8),
                                        AppText(
                                          text: "Change Image",
                                          size: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  CustomAppButton(
                                    onTap: () =>
                                        controller.removeSelectedImage(),
                                    color: Colors.red.shade50,
                                    textColor: Colors.red.shade700,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        FaIcon(
                                          FontAwesomeIcons.trash,
                                          size: 12,
                                          color: Colors.red.shade700,
                                        ),
                                        const SizedBox(width: 6),
                                        AppText(
                                          text: "Remove",
                                          size: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red.shade700,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              InkWell(
                                onTap: () => controller.pickContentImage(),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 20, horizontal: 16),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const FaIcon(
                                          FontAwesomeIcons.cloudArrowUp,
                                          size: 24,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const AppText(
                                        text:
                                            'Click to select or upload an image',
                                        size: 14,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                      const SizedBox(height: 4),
                                      const AppText(
                                        text:
                                            'Image will automatically upload to Firebase Storage (JPG, PNG, WEBP)',
                                        size: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(height: 14),
                                      CustomAppButton(
                                        onTap: () =>
                                            controller.pickContentImage(),
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(10),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            FaIcon(
                                              FontAwesomeIcons.image,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 8),
                                            AppText(
                                              text: "Select Image",
                                              size: 13,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (isUploading) ...[
                              const SizedBox(height: 12),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomCircularProgressIndicator(
                                    height: 16,
                                    width: 16,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 8),
                                  AppText(
                                    text:
                                        "Uploading image to Firebase Storage...",
                                    size: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Dialog Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const AppText(
                    text: 'Cancel',
                    size: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Obx(() {
                  return CustomAppButton(
                    onTap: () => controller.submitContent(context),
                    isLoading: controller.isSaving.value,
                    title: 'Save Content',
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
