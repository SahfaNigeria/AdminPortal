import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_pagination/firebase_pagination.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/health_professionals.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_filter_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_count_filter_chips.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_circular_progress_indicator.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_initial_loader_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_search_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/responsive_arrangement_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/statistics_card_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/users_expandable_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'health_professional_controller.dart';

class HealthProfessionalTab extends GetView<HealthProfessionalController> {
  const HealthProfessionalTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        // Statistics Cards Section for Health Professionals
        Obx(() {
          return ResponsiveArrangementWidget(
            spacing: 16,
            children: [
              StatisticsCardWidget(
                title: "Total Professionals",
                subtitle: "Registered on platform",
                value: controller.totalProfessionals,
                icon: FontAwesomeIcons.userDoctor,
                accentColor: AppColors.primary,
                onTap: () => controller.clearFilter(),
              ),
              StatisticsCardWidget(
                title: "Approved Professionals",
                subtitle: "Verified health staff",
                value: controller.approvedProfessionals,
                icon: FontAwesomeIcons.circleCheck,
                accentColor: const Color(0xFF10B981),
                onTap: () => controller.setStatusFilter('Approved'),
              ),
              StatisticsCardWidget(
                title: "Pending Approval",
                subtitle: "Awaiting verification",
                value: controller.pendingProfessionals,
                icon: FontAwesomeIcons.clock,
                accentColor: const Color(0xFFF59E0B),
                onTap: () => controller.setStatusFilter('Pending'),
              ),
              StatisticsCardWidget(
                title: "Health Facilities",
                subtitle: "Unique facilities",
                value: controller.totalFacilities,
                icon: FontAwesomeIcons.buildingUser,
                accentColor: const Color(0xFF8B5CF6),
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
                fieldTitle: "Health Professionals",
                controller: controller.searchController,
                onChanged: (val) => controller.filterHealthProfessionals(val),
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
                onTap: () => controller.searchHealthProfessionals(),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Status Filter Chips & Reset Button
        Obx(() {
          final currentStatus = controller.selectedStatusFilter.value;
          final currentCountry = controller.selectedCountry.value;
          final hasSearchText =
              controller.searchController.text.trim().isNotEmpty;

          return Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildFilterChip(
                label: 'All (${controller.totalProfessionals})',
                isSelected: currentStatus == 'All',
                onTap: () => controller.setStatusFilter('All'),
              ),
              _buildFilterChip(
                label: 'Approved (${controller.approvedProfessionals})',
                isSelected: currentStatus == 'Approved',
                color: const Color(0xFF10B981),
                onTap: () => controller.setStatusFilter('Approved'),
              ),
              _buildFilterChip(
                label: 'Pending (${controller.pendingProfessionals})',
                isSelected: currentStatus == 'Pending',
                color: const Color(0xFFF59E0B),
                onTap: () => controller.setStatusFilter('Pending'),
              ),
              if (currentCountry != null ||
                  currentStatus != 'All' ||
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

        Obx(() {
          final countryCounts = controller.countryCounts;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: CountryCountFilterChips(
              countryCounts: countryCounts,
              totalUsers: controller.totalProfessionals,
              selectedCountry: controller.selectedCountry.value,
              onSelected: controller.setSelectedCountry,
            ),
          );
        }),

        const SizedBox(height: 10),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Obx(() {
            if (controller.isLoadingStats.value &&
                controller.allHealthProfessionals.isEmpty) {
              return const Center(
                child: CustomCircularProgressIndicator(
                  height: 30,
                  width: 30,
                  color: AppColors.primary,
                ),
              );
            }

            if (controller.isSearchActive.value) {
              if (controller.filteredHealthProfessionals.isEmpty) {
                return const Center(
                  child:
                      AppText(text: "No health professionals found.", size: 18),
                );
              }
              return ListView.builder(
                itemCount: controller.filteredHealthProfessionals.length,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemBuilder: (context, index) => _buildProfessional(
                  controller.filteredHealthProfessionals[index],
                ),
              );
            }

            return FirestorePagination(
              key: const ValueKey("health-professionals-pagination"),
              bottomLoader: CustomCircularProgressIndicator(
                height: 20,
                color: AppColors.primary,
                width: 20,
              ),
              query: FirebaseReference.healthProfessionals
                  .orderBy(FieldPath.documentId),
              limit: 20,
              initialLoader: CustomInitialLoaderWidget(),
              onEmpty: Center(
                child: AppText(
                  text: "No health professionals found.",
                  size: 26,
                ),
              ),
              itemBuilder: (context, documents, index) {
                final document = documents[index]
                    as QueryDocumentSnapshot<Map<String, dynamic>>;
                return _buildProfessional(
                  HealthProfessionalsModel.fromFirestore(document),
                );
              },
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

  Widget _buildProfessional(HealthProfessionalsModel professional) {
    final bool isApproved = professional.approved;
    final String villageTown = professional.villageTown;
    final String cityValue = professional.cityValue;
    final String stateValue = professional.stateValue;
    final String countryValue = professional.countryValue;

    final List<String> locationParts = [
      if (villageTown.isNotEmpty) villageTown,
      if (cityValue.isNotEmpty) cityValue,
      if (stateValue.isNotEmpty) stateValue,
      if (countryValue.isNotEmpty) countryValue,
    ];

    final Map<String, String> additionalDetails = {};
    if (professional.position.trim().isNotEmpty) {
      additionalDetails["Position"] = professional.position.trim();
    }
    if (professional.healthFacility.trim().isNotEmpty) {
      additionalDetails["Health Facility"] = professional.healthFacility.trim();
    }
    if (professional.professional.trim().isNotEmpty) {
      additionalDetails["Professional Type"] = professional.professional.trim();
    }
    if (professional.qualificationNumber.trim().isNotEmpty) {
      additionalDetails["Qualification Number"] =
          professional.qualificationNumber.trim();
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
    if (professional.createdAt != null) {
      additionalDetails["Created At"] = professional.createdAt.toString();
    }

    return Obx(
      () => UsersExpandableWidget(
        userName: professional.fullName,
        userId: professional.midWifeId,
        userRole: "Health Professional",
        status: isApproved ? "Approved" : "Pending",
        email: professional.email,
        isLoading:
            controller.updatingProfessionalIds.contains(professional.midWifeId),
        phoneNumber: professional.phoneNumber,
        registrationDate: professional.createdAt?.toString(),
        location: locationParts.isNotEmpty ? locationParts.join(", ") : null,
        imageUrl: professional.midWifeImage,
        additionalDetails: additionalDetails,
        isApproved: isApproved,
        additionalActions: professional.email.trim().isEmpty
            ? null
            : [
                CustomAppButton(
                  title: "Send reset link",
                  isLoading: controller.sendingPasswordResetIds
                      .contains(professional.midWifeId),
                  onTap: () => controller.sendPasswordResetLink(
                    professional.midWifeId,
                    professional.email,
                  ),
                ),
              ],
        onApprovalChanged: (value) {
          controller.updateApproval(value, professional.midWifeId);
        },
      ),
    );
  }
}
