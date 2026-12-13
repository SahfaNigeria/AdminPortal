import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:jambomama_nigeria_admin_portal/core/routes/route_helper.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/modules/hospitals/hospital_page_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/hospital_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_responsive_builder.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_search_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_single_child_scroll_view.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_count_filter_chips.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/dash_board_section_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/empty_state_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/responsive_arrangement_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/skeleton_loading_widgets.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/statistics_card_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/users_expandable_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/date_time_formatter.dart';
import 'package:material_ui/material_ui.dart';

class HospitalsPage extends GetView<HospitalPageController> {
  const HospitalsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomResponsiveBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.isMobile;

        return CustomSingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              // Overview Statistics Section
              DashBoardSectionWidget(
                title: "Health Facilities Overview",
                subtitle:
                    "Real-time statistics of platform registered health facilities",
                icon: FontAwesomeIcons.hospital,
                child: Obx(() {
                  return ResponsiveArrangementWidget(
                    spacing: 16,
                    children: [
                      StatisticsCardWidget(
                        title: "Total Health Facilities",
                        subtitle: "All registered facilities",
                        value: controller.totalHospitals,
                        icon: FontAwesomeIcons.hospital,
                        accentColor: AppColors.primary,
                        onTap: () => controller.setStatusFilter('All'),
                      ),
                      StatisticsCardWidget(
                        title: "Approved Health Facilities",
                        subtitle: "Verified platform facilities",
                        value: controller.approvedHospitals,
                        icon: FontAwesomeIcons.circleCheck,
                        accentColor: const Color(0xFF10B981),
                        onTap: () => controller.setStatusFilter('Approved'),
                      ),
                      StatisticsCardWidget(
                        title: "Pending Health Facilities",
                        subtitle: "Awaiting verification",
                        value: controller.pendingHospitals,
                        icon: FontAwesomeIcons.clock,
                        accentColor: const Color(0xFFF59E0B),
                        onTap: () => controller.setStatusFilter('Pending'),
                      ),
                    ],
                  );
                }),
              ),

              const SizedBox(height: 24),

              // Health Facility Management Section
              DashBoardSectionWidget(
                title: "Health Facility Management",
                subtitle:
                    "Search, filter, approve, and manage registered health facilities",
                icon: FontAwesomeIcons.sliders,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isMobile) ...[
                      Row(
                        children: [
                          Expanded(
                            child: CustomSearchTextField(
                              fieldTitle: "Health Facilities",
                              controller: controller.searchController,
                              onChanged: (val) =>
                                  controller.filterHospitals(val),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(
                            () => CustomAppButton(
                              child: const FaIcon(
                                FontAwesomeIcons.magnifyingGlass,
                                size: 20,
                                color: AppColors.surface,
                              ),
                              isLoading: controller.isSearchLoading.value,
                              onTap: () => controller.searchHospitals(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: CustomAppButton(
                          color: AppColors.primary,
                          onTap: () =>
                              context.goNamed(RouteHelpers.adminAddHospitals),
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
                                text: "Add Health Facility",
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
                              fieldTitle: "Health Facilities",
                              controller: controller.searchController,
                              onChanged: (val) =>
                                  controller.filterHospitals(val),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(
                            () => CustomAppButton(
                              child: const FaIcon(
                                FontAwesomeIcons.magnifyingGlass,
                                size: 20,
                                color: AppColors.surface,
                              ),
                              isLoading: controller.isSearchLoading.value,
                              onTap: () => controller.searchHospitals(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          CustomAppButton(
                            color: AppColors.primary,
                            onTap: () =>
                                context.goNamed(RouteHelpers.adminAddHospitals),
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
                                  text: "Add Health Facility",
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

                    // Status Filter Controls
                    Obx(() {
                      final currentFilter =
                          controller.selectedStatusFilter.value;

                      return Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _buildDropdownFilter(
                            label: 'Status Filter',
                            value: currentFilter,
                            items: const ['All', 'Approved', 'Pending'],
                            icon: FontAwesomeIcons.filter,
                            onChanged: (val) {
                              if (val != null) {
                                controller.setStatusFilter(val);
                              }
                            },
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildFilterChip(
                                label: 'All (${controller.totalHospitals})',
                                isSelected: currentFilter == 'All',
                                onTap: () => controller.setStatusFilter('All'),
                              ),
                              _buildFilterChip(
                                label:
                                    'Approved (${controller.approvedHospitals})',
                                isSelected: currentFilter == 'Approved',
                                color: const Color(0xFF10B981),
                                onTap: () =>
                                    controller.setStatusFilter('Approved'),
                              ),
                              _buildFilterChip(
                                label:
                                    'Pending (${controller.pendingHospitals})',
                                isSelected: currentFilter == 'Pending',
                                color: const Color(0xFFF59E0B),
                                onTap: () =>
                                    controller.setStatusFilter('Pending'),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: 12),

                    Obx(
                      () => CountryCountFilterChips(
                        countryCounts: controller.countryCounts,
                        totalUsers: controller.totalHospitals,
                        selectedCountry: controller.selectedCountry.value,
                        onSelected: controller.setSelectedCountry,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Filtered Status Badge Indicator (if filter is active)
                    Obx(() {
                      final currentFilter =
                          controller.selectedStatusFilter.value;
                      final currentCountry = controller.selectedCountry.value;
                      final hasTextSearch =
                          controller.searchQuery.value.isNotEmpty;

                      if (!controller.isSearchActive) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (currentFilter != 'All') ...[
                              const AppText(
                                text: "Filtered by status:",
                                size: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppText(
                                      text: currentFilter,
                                      size: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () =>
                                          controller.setStatusFilter('All'),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (hasTextSearch ||
                                currentFilter != 'All' ||
                                currentCountry != null) ...[
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: controller.clearSearch,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.red.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      FaIcon(
                                        FontAwesomeIcons.rotateLeft,
                                        size: 10,
                                        color: Colors.red.shade700,
                                      ),
                                      const SizedBox(width: 6),
                                      AppText(
                                        text: "Reset all filters",
                                        size: 11.5,
                                        color: Colors.red.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 10),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Obx(() {
                        if (controller.isLoadingStats.value &&
                            controller.allHospitals.isEmpty) {
                          return const UserListSkeleton();
                        }

                        final loadError = controller.loadError.value;
                        if (loadError != null) {
                          final colorScheme = Theme.of(context).colorScheme;
                          return Center(
                            child: Padding(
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
                            ),
                          );
                        }

                        final hospitals = controller.displayHospitals;
                        if (hospitals.isEmpty) {
                          final bool isFiltered = controller.isSearchActive;
                          return EmptyStateWidget(
                            title: isFiltered
                                ? 'No Matching Facilities'
                                : 'No Health Facilities',
                            message: isFiltered
                                ? 'No health facilities match your current search query or filter.'
                                : 'No health facilities or hospitals have been registered yet.',
                            icon: isFiltered
                                ? FontAwesomeIcons.magnifyingGlass
                                : FontAwesomeIcons.hospital,
                            actionLabel: isFiltered ? 'Reset filters' : null,
                            onAction:
                                isFiltered ? controller.clearSearch : null,
                          );
                        }

                        return ListView.builder(
                          itemCount: hospitals.length,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemBuilder: (context, index) => _buildHospital(
                            hospitals[index],
                            key: ValueKey(hospitals[index].id),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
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
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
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

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final activeColor = color ?? AppColors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.15)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: AppText(
          text: label,
          size: 12.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? activeColor : AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildHospital(HospitalModel hospital, {required Key key}) {
    final bool isVerified = hospital.status;
    final String address = hospital.address;
    final String district = hospital.district;

    final List<String> locationParts = [
      if (address.isNotEmpty) address,
      if (district.isNotEmpty) district,
    ];

    final Map<String, String> additionalDetails = {};
    if (hospital.type.trim().isNotEmpty) {
      additionalDetails["Facility Type"] = hospital.type.trim();
    }
    if (address.isNotEmpty) {
      additionalDetails["Address"] = address;
    }
    if (district.isNotEmpty) {
      additionalDetails["District"] = district;
    }
    if (hospital.latitude != 0 || hospital.longitude != 0) {
      additionalDetails["Coordinates"] =
          "${hospital.latitude}° N, ${hospital.longitude}° E";
    }
    if (hospital.submittedBy.isNotEmpty) {
      additionalDetails["Submitted By"] = hospital.submittedBy;
    }
    if (hospital.createdAt != null) {
      additionalDetails["Created At"] =
          DateTimeFormatter.formatDateTime(hospital.createdAt);
    }
    if (hospital.verifiedAt != null) {
      additionalDetails["Verified At"] =
          DateTimeFormatter.formatDateTime(hospital.verifiedAt);
    }

    return Obx(
      () => UsersExpandableWidget(
        key: key,
        userName: hospital.name.isNotEmpty
            ? hospital.name
            : "Unnamed Health Facility",
        userId: hospital.id,
        IdName: "ID:",
        userRole: "Health Facility",
        status: isVerified ? "Approved" : "Pending",
        email: hospital.email.isNotEmpty ? hospital.email : null,
        phoneNumber:
            hospital.phoneNumber.isNotEmpty ? hospital.phoneNumber : null,
        registrationDate: DateTimeFormatter.formatDateTime(hospital.createdAt),
        location: locationParts.isNotEmpty ? locationParts.join(", ") : null,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: FaIcon(
            FontAwesomeIcons.hospital,
            size: 18,
            color: AppColors.primary,
          ),
        ),
        additionalDetails: additionalDetails,
        isApproved: isVerified,
        isLoading: controller.updatingHospitalIds.contains(hospital.id),
        onApprovalChanged: (value) {
          controller.updateApproval(value, hospital.id);
        },
      ),
    );
  }
}
