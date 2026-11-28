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
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_search_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/dashboard_container_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/responsive_arrangement_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/statistics_card_widget.dart';
import 'package:material_ui/material_ui.dart';

class ContentsPage extends GetView<ContentController> {
  const ContentsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),

        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 680;
            final introduction = Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.bookOpen,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: 'Content',
                        size: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(height: 4),
                      AppText(
                        text: 'Manage learning resources and translations',
                        size: 13,
                        color: AppColors.textSecondary,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            );
            final addButton = CustomAppButton(
              onTap: () => _openAddEditDialog(context),
              borderRadius: BorderRadius.circular(10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  FaIcon(FontAwesomeIcons.plus, size: 13, color: Colors.white),
                  SizedBox(width: 8),
                  AppText(
                    text: 'Add content',
                    color: Colors.white,
                    size: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
            );

            return DashboardContainerWidget(
              padding: const EdgeInsets.all(20),
              child: isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        introduction,
                        const SizedBox(height: 16),
                        addButton,
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: introduction),
                        const SizedBox(width: 20),
                        addButton,
                      ],
                    ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Stats Overview Row - Using ResponsiveArrangementWidget to prevent grid overflows
        Obx(() {
          return ResponsiveArrangementWidget(
            // spacing: 16,
            children: [
              StatisticsCardWidget(
                title: 'Total Contents',
                value: controller.totalCount,
                icon: FontAwesomeIcons.layerGroup,
                accentColor: AppColors.primary,
                onTap: () => controller.selectedStatusFilter.value = 'All',
              ),
              StatisticsCardWidget(
                title: 'Active Items',
                value: controller.activeCount,
                icon: FontAwesomeIcons.circleCheck,
                accentColor: const Color(0xFF10B981),
                onTap: () => controller.selectedStatusFilter.value = 'Active',
              ),
              StatisticsCardWidget(
                title: 'Inactive Items',
                value: controller.inactiveCount,
                icon: FontAwesomeIcons.circlePause,
                accentColor: const Color(0xFFF59E0B),
                onTap: () =>
                    controller.selectedStatusFilter.value = 'Inactive',
              ),
              StatisticsCardWidget(
                title: 'Modules',
                value: controller.availableModules.length - 1 < 0
                    ? 0
                    : controller.availableModules.length - 1,
                icon: FontAwesomeIcons.cubes,
                accentColor: const Color(0xFF6366F1),
              ),
            ],
          );
        }),

        const SizedBox(height: 20),

        // Search & Filter Toolbar Container
        DashboardContainerWidget(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Search Input
                  SizedBox(
                    width: 320,
                    child: CustomSearchTextField(
                      controller: controller.searchController,
                      fieldTitle: "Content (title, paragraph, module...)",
                      onChanged: (val) {
                        controller.searchQuery.value = val;
                      },
                    ),
                  ),

                  // Module Filter
                  Obx(() {
                    return _buildDropdownFilter(
                      label: 'Module',
                      value: controller.selectedModuleFilter.value,
                      items: controller.availableModules,
                      onChanged: (val) {
                        if (val != null) {
                          controller.selectedModuleFilter.value = val;
                        }
                      },
                    );
                  }),

                  // Type Filter
                  Obx(() {
                    return _buildDropdownFilter(
                      label: 'Type',
                      value: controller.selectedTypeFilter.value,
                      items: controller.availableTypes,
                      onChanged: (val) {
                        if (val != null) {
                          controller.selectedTypeFilter.value = val;
                        }
                      },
                    );
                  }),

                  // Status Filter
                  Obx(() {
                    return _buildDropdownFilter(
                      label: 'Status',
                      value: controller.selectedStatusFilter.value,
                      items: const ['All', 'Active', 'Inactive'],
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.language_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      const AppText(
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
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Main Contents List
        Obx(() {
          if (controller.isLoading.value) {
            return const DashboardContainerWidget(
              padding: EdgeInsets.all(50),
              child: Center(
                child: CustomCircularProgressIndicator(
                  height: 36,
                  width: 36,
                  color: AppColors.primary,
                ),
              ),
            );
          }

          final list = controller.filteredContents;

          if (list.isEmpty) {
            return DashboardContainerWidget(
              padding: const EdgeInsets.all(56),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.find_in_page_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const AppText(
                      text: 'No contents match your filters',
                      size: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    const SizedBox(height: 6),
                    AppText(
                      text:
                          'Try searching for another keyword or reset your filter settings.',
                      size: 13,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final content = list[index];
              return _ContentItemCard(
                content: content,
                previewLang: controller.selectedPreviewLanguage.value,
                onEdit: () => _openAddEditDialog(context, content: content),
                onToggleActive: () => controller.toggleActiveStatus(content),
                onDelete: () => controller.deleteContent(content, context),
              );
            },
          );
        }),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            text: '$label: ',
            size: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isDense: true,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              onChanged: onChanged,
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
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

/// Modern Card representation of a Content document
class _ContentItemCard extends StatelessWidget {
  final ContentModel content;
  final String previewLang;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  const _ContentItemCard({
    Key? key,
    required this.content,
    required this.previewLang,
    required this.onEdit,
    required this.onToggleActive,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final titleText = content.getTitle(previewLang);
    final firstPara = content.getFirstParagraph(previewLang);
    final secPara = content.getSecParagraph(previewLang);
    final thirdPara = content.getThirdParagraph(previewLang);
    final timeStr = content.getTimeText(previewLang);
    final langs = content.configuredLanguages;

    return DashboardContainerWidget(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Display Order, Tags, and Active Switch
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Display order pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: AppText(
                        text: 'Order #${content.displayOrder}',
                        size: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),

                    // Module pill
                    if (content.module.isNotEmpty)
                      _buildBadge(
                        text: 'Module: ${content.module}',
                        bgColor: const Color(0xFFEEF2FF),
                        textColor: const Color(0xFF4F46E5),
                      ),

                    // SubType pill
                    if (content.subType.isNotEmpty)
                      _buildBadge(
                        text: content.subType,
                        bgColor: const Color(0xFFF0FDF4),
                        textColor: const Color(0xFF166534),
                      ),

                    // Type pill
                    if (content.type.isNotEmpty)
                      _buildBadge(
                        text: content.type,
                        bgColor: const Color(0xFFFEF3C7),
                        textColor: const Color(0xFFB45309),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Active / Inactive Status Switch
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    text: content.isActive ? 'Active' : 'Inactive',
                    size: 12,
                    fontWeight: FontWeight.w600,
                    color: content.isActive
                        ? const Color(0xFF10B981)
                        : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Switch(
                    value: content.isActive,
                    activeThumbColor: const Color(0xFF10B981),
                    onChanged: (_) => onToggleActive(),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Card Main Body: Thumbnail Image + Details Column
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Thumbnail
              if (content.imageUrl.isNotEmpty) ...[
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: CachedNetworkImageWidget(
                    imageUrl: content.imageUrl,
                    borderRadius: BorderRadius.circular(14),
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 18),
              ] else ...[
                // Placeholder image graphic
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey.shade400,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 18),
              ],

              // Details Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Time Badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppText(
                            text: titleText.isNotEmpty
                                ? titleText
                                : 'Untranslated in (${previewLang.toUpperCase()})',
                            size: 16,
                            fontWeight: FontWeight.bold,
                            color: titleText.isNotEmpty
                                ? AppColors.textPrimary
                                : Colors.red.shade300,
                          ),
                        ),
                        if (timeStr.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 13,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                AppText(
                                  text: timeStr,
                                  size: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 10),

                    // First Paragraph
                    if (firstPara.isNotEmpty) ...[
                      AppText(
                        text: firstPara,
                        size: 13,
                        color: AppColors.textPrimary.withValues(alpha: 0.9),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Second Paragraph
                    if (secPara.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              text: 'P2: ',
                              size: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            Expanded(
                              child: AppText(
                                text: secPara,
                                size: 12,
                                color: AppColors.textSecondary,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],

                    // Third Paragraph
                    if (thirdPara.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              text: 'P3: ',
                              size: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                            Expanded(
                              child: AppText(
                                text: thirdPara,
                                size: 12,
                                color: AppColors.textSecondary,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),

          // Footer Row: Translation Badges + Action Buttons
          Row(
            children: [
              const AppText(
                text: 'Available Languages:',
                size: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 6,
                children: ['en', 'fr', 'pt', 'sw'].map((langCode) {
                  final hasLang = langs.contains(langCode);
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: hasLang
                          ? const Color(0xFFDCFCE7)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: hasLang
                            ? const Color(0xFF86EFAC)
                            : Colors.transparent,
                      ),
                    ),
                    child: AppText(
                      text: langCode.toUpperCase(),
                      size: 10,
                      fontWeight: FontWeight.bold,
                      color: hasLang
                          ? const Color(0xFF15803D)
                          : Colors.grey.shade500,
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),

              // Edit Button
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.penToSquare,
                  size: 15,
                  color: AppColors.primary,
                ),
                tooltip: 'Edit Content',
                onPressed: onEdit,
              ),

              // Delete Button
              IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.trash,
                  size: 15,
                  color: Colors.redAccent,
                ),
                tooltip: 'Delete Content',
                onPressed: onDelete,
              ),
            ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                      AppText(
                        text: isEdit ? 'Edit Content' : 'Add New Content',
                        size: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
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

            // Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Language Selection Tabs
                    const AppText(
                      text: 'Language Translations (Select tab to edit language fields)',
                      size: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 10),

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

                    // Inputs for currently selected language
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

                            // Title Field
                            const AppText(
                              text: 'Title',
                              size: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 4),
                            AppTextField(
                              controller: controller.titleControllers[lang],
                              hintText:
                                  'e.g. Learn about your baby: 36 weeks',
                              enabled: true,
                            ),

                            const SizedBox(height: 12),

                            // Time Text Field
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
                                      BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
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
                                      BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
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
                                      BorderSide(color: AppColors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 24),

                    // Metadata and Settings Section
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
                        // Module Input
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

                        // SubType Input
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

                        // Type Input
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
                        // Display Order Input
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

                        // Image URL Input & Live Thumbnail Preview
                        SizedBox(
                          width: 470,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppText(
                                text: 'Image URL',
                                size: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: controller.imageUrlController,
                                      hintText: 'https://...',
                                      enabled: true,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  // Live Image Preview Box
                                  ValueListenableBuilder<TextEditingValue>(
                                    valueListenable:
                                        controller.imageUrlController,
                                    builder: (context, value, child) {
                                      final url = value.text.trim();
                                      if (url.isEmpty) {
                                        return const SizedBox();
                                      }
                                      return Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                        ),
                                        child: CachedNetworkImageWidget(
                                          imageUrl: url,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          fit: BoxFit.cover,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Active Switch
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
                                  Switch(
                                    value: controller.isActive.value,
                                    activeThumbColor: const Color(0xFF10B981),
                                    onChanged: (val) {
                                      controller.isActive.value = val;
                                    },
                                  ),
                                  AppText(
                                    text: controller.isActive.value
                                        ? 'Active'
                                        : 'Inactive',
                                    size: 12,
                                    fontWeight: FontWeight.bold,
                                    color: controller.isActive.value
                                        ? const Color(0xFF10B981)
                                        : Colors.grey,
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Action Buttons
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
