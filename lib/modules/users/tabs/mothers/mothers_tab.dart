import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/mothers_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_filter_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_count_filter_chips.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_circular_progress_indicator.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_search_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/empty_state_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/responsive_arrangement_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/statistics_card_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/users_expandable_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mothers_controller.dart';

class MothersTab extends GetView<MothersController> {
  const MothersTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        // Statistics Cards Section for Mothers
        Obx(() {
          return ResponsiveArrangementWidget(
            spacing: 16,
            children: [
              StatisticsCardWidget(
                title: "Total Mothers",
                subtitle: "Registered on platform",
                value: controller.totalMothers,
                icon: FontAwesomeIcons.hospitalUser,
                accentColor: AppColors.primary,
                onTap: () => controller.clearFilter(),
              ),
              StatisticsCardWidget(
                title: "With Hospital",
                subtitle: "Assigned health facility",
                value: controller.mothersWithHospital,
                icon: FontAwesomeIcons.hospital,
                accentColor: const Color(0xFF10B981),
                onTap: () => controller.setHospitalFilter('Assigned'),
              ),
              StatisticsCardWidget(
                title: "With Email",
                subtitle: "Registered email address",
                value: controller.mothersWithEmail,
                icon: FontAwesomeIcons.envelope,
                accentColor: const Color(0xFF6366F1),
              ),
              StatisticsCardWidget(
                title: "Countries",
                subtitle: "Represented regions",
                value: controller.totalCountries,
                icon: FontAwesomeIcons.globe,
                accentColor: const Color(0xFFF59E0B),
              ),
            ],
          );
        }),

        const SizedBox(height: 20),

        // Search & Country Filter Row
        Row(
          children: [
            Expanded(
              child: CustomSearchTextField(
                fieldTitle: "Mothers",
                controller: controller.searchController,
                onChanged: (val) => controller.filterMothers(val),
              ),
            ),
            const SizedBox(width: 10),
            Obx(
              () => CountryFilterButton(
                selectedCountry: controller.selectedCountry.value,
                onChanged: controller.setSelectedCountry,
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
                onTap: () => controller.searchMothers(),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Obx(
          () => CountryCountFilterChips(
            countryCounts: controller.countryCounts,
            totalUsers: controller.totalMothers,
            selectedCountry: controller.selectedCountry.value,
            onSelected: controller.setSelectedCountry,
          ),
        ),

        const SizedBox(height: 8),

        // Hospital Filter Segment Chips & Reset Action
        Obx(() {
          final currentHospitalFilter = controller.selectedHospitalFilter.value;
          final currentCountry = controller.selectedCountry.value;
          final hasSearchText =
              controller.searchController.text.trim().isNotEmpty;

          return Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildFilterChip(
                label: 'All (${controller.totalMothers})',
                isSelected: currentHospitalFilter == 'All',
                onTap: () => controller.setHospitalFilter('All'),
              ),
              _buildFilterChip(
                label: 'With Hospital (${controller.mothersWithHospital})',
                isSelected: currentHospitalFilter == 'Assigned',
                color: const Color(0xFF10B981),
                onTap: () => controller.setHospitalFilter('Assigned'),
              ),
              _buildFilterChip(
                label:
                    'Without Hospital (${controller.totalMothers - controller.mothersWithHospital})',
                isSelected: currentHospitalFilter == 'Unassigned',
                color: const Color(0xFFF59E0B),
                onTap: () => controller.setHospitalFilter('Unassigned'),
              ),
              if (currentCountry != null ||
                  currentHospitalFilter != 'All' ||
                  hasSearchText) ...[
                const SizedBox(width: 4),
                InkWell(
                  onTap: controller.clearFilter,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.red.shade200),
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
                          text: "Reset filters",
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
          );
        }),

        const SizedBox(height: 10),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Obx(() {
            if (controller.isLoadingStats.value &&
                controller.allMothers.isEmpty) {
              return const Center(
                child: CustomCircularProgressIndicator(
                  height: 30,
                  width: 30,
                  color: AppColors.primary,
                ),
              );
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

            final mothers = controller.isSearchActive.value
                ? controller.filteredMothers
                : controller.allMothers;
            if (mothers.isEmpty) {
              final bool isFiltered = controller.isSearchActive.value;
              return EmptyStateWidget(
                title: isFiltered
                    ? 'No Matching Mothers'
                    : 'No Mothers Registered',
                message: isFiltered
                    ? 'No mother profiles match your search query or country filter.'
                    : 'There are currently no registered mothers in the system.',
                icon: isFiltered
                    ? FontAwesomeIcons.magnifyingGlass
                    : FontAwesomeIcons.personBreastfeeding,
                actionLabel: isFiltered ? 'Clear filters' : null,
                onAction: isFiltered ? controller.clearFilter : null,
              );
            }
            return ListView.builder(
              itemCount: mothers.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index) => _buildMother(
                mothers[index],
                key: ValueKey(mothers[index].motherId),
              ),
            );
          }),
        ),
      ],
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

  Widget _buildMother(MothersModel mother, {required Key key}) {
    final String address = mother.address;
    final String villageTown = mother.villageTown;
    final String cityValue = mother.cityValue;
    final String stateValue = mother.stateValue;
    final String countryValue = mother.countryValue;

    final List<String> locationParts = [
      if (address.isNotEmpty) address,
      if (villageTown.isNotEmpty) villageTown,
      if (cityValue.isNotEmpty) cityValue,
      if (stateValue.isNotEmpty) stateValue,
      if (countryValue.isNotEmpty) countryValue,
    ];

    final Map<String, String> additionalDetails = {};
    if (mother.dateOfBirth.isNotEmpty) {
      additionalDetails["Date of Birth"] = mother.dateOfBirth;
    }
    if (mother.hospital.trim().isNotEmpty) {
      additionalDetails["Hospital"] = mother.hospital.trim();
    }
    if (address.isNotEmpty) {
      additionalDetails["Address"] = address;
    }
    if (villageTown.isNotEmpty) {
      additionalDetails["Village / Town"] = villageTown;
    }
    if (cityValue.isNotEmpty) {
      additionalDetails["City"] = cityValue;
    }
    if (stateValue.isNotEmpty) {
      additionalDetails["State"] = stateValue;
    }
    if (countryValue.isNotEmpty) {
      additionalDetails["Country"] = countryValue;
    }
    if (mother.profileImageType.isNotEmpty) {
      additionalDetails["Profile Image Type"] = mother.profileImageType;
    }

    return Obx(
      () => UsersExpandableWidget(
        key: key,
        userName: mother.fullName,
        userId: mother.motherId,
        userRole: "Mother",
        status: "Active",
        email: mother.email,
        phoneNumber: mother.phoneNumber,
        location: locationParts.isNotEmpty ? locationParts.join(", ") : null,
        imageUrl: mother.profileImage,
        additionalDetails: additionalDetails,
        isApproved: true,
        additionalActions: mother.email.trim().isEmpty
            ? null
            : [
                CustomAppButton(
                  title: "Send reset link",
                  isLoading: controller.sendingPasswordResetIds
                      .contains(mother.motherId),
                  onTap: () => controller.sendPasswordResetLink(
                    mother.motherId,
                    mother.email,
                  ),
                ),
              ],
      ),
    );
  }
}
