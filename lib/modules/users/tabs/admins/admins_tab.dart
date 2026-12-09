import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:country_picker/country_picker.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/modules/users/tabs/admins/admins_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_count_filter_chips.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_filter_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_circular_progress_indicator.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_search_text_field.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_selection_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/empty_state_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/responsive_arrangement_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/statistics_card_widget.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/users_expandable_widget.dart';
import 'package:material_ui/material_ui.dart';

class AdminsTab extends GetView<AdminsController> {
  const AdminsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        // Statistics Cards Section for Admins
        Obx(() {
          return ResponsiveArrangementWidget(
            spacing: 16,
            children: [
              StatisticsCardWidget(
                title: "Total Admins",
                subtitle: "Platform administrators",
                value: controller.totalAdmins,
                icon: FontAwesomeIcons.userShield,
                accentColor: AppColors.primary,
                onTap: () => controller.clearAdminSearch(),
              ),
              StatisticsCardWidget(
                title: "Approved Admins",
                subtitle: "Active administrators",
                value: controller.approvedAdmins,
                icon: FontAwesomeIcons.circleCheck,
                accentColor: const Color(0xFF10B981),
                onTap: () => controller.setStatusFilter('Approved'),
              ),
              StatisticsCardWidget(
                title: "Pending Approval",
                subtitle: "Awaiting super admin review",
                value: controller.pendingAdmins,
                icon: FontAwesomeIcons.clock,
                accentColor: const Color(0xFFF59E0B),
                onTap: () => controller.setStatusFilter('Pending'),
              ),
              StatisticsCardWidget(
                title: "Super Admins",
                subtitle: "Full control access",
                value: controller.superAdminsCount,
                icon: FontAwesomeIcons.shieldHalved,
                accentColor: const Color(0xFF6366F1),
                onTap: () => controller.setRoleFilter(
                    controller.selectedRoleFilter.value == 'Super Admin'
                        ? 'All'
                        : 'Super Admin'),
              ),
            ],
          );
        }),

        const SizedBox(height: 20),

        // Search Row
        Row(
          children: [
            Expanded(
              child: CustomSearchTextField(
                fieldTitle: 'Admins',
                controller: controller.searchController,
                onChanged: (val) => controller.searchAdmins(val),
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
                isLoading: controller.isLoading.value,
                onTap: () => controller.searchAdmins(),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Status & Role Filter Segment Chips
        Obx(() {
          final currentStatus = controller.selectedStatusFilter.value;
          final currentRole = controller.selectedRoleFilter.value;
          final currentCountry = controller.selectedCountry.value;
          final hasSearchText = controller.searchQuery.value.isNotEmpty;

          return Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildFilterChip(
                label: 'All (${controller.totalAdmins})',
                isSelected: currentStatus == 'All' && currentRole == 'All',
                onTap: () => controller.clearAdminSearch(),
              ),
              _buildFilterChip(
                label: 'Approved (${controller.approvedAdmins})',
                isSelected: currentStatus == 'Approved',
                color: const Color(0xFF10B981),
                onTap: () => controller.setStatusFilter('Approved'),
              ),
              _buildFilterChip(
                label: 'Pending (${controller.pendingAdmins})',
                isSelected: currentStatus == 'Pending',
                color: const Color(0xFFF59E0B),
                onTap: () => controller.setStatusFilter('Pending'),
              ),
              _buildFilterChip(
                label: 'Super Admins (${controller.superAdminsCount})',
                isSelected: currentRole == 'Super Admin',
                color: const Color(0xFF6366F1),
                onTap: () => controller.setRoleFilter(
                    currentRole == 'Super Admin' ? 'All' : 'Super Admin'),
              ),
              if (currentStatus != 'All' ||
                  currentRole != 'All' ||
                  currentCountry != null ||
                  hasSearchText) ...[
                const SizedBox(width: 4),
                InkWell(
                  onTap: controller.clearAdminSearch,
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
          if (controller.isLoading.value) {
            return const SizedBox.shrink();
          }
          final countryCounts = controller.countryCounts;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: CountryCountFilterChips(
              countryCounts: countryCounts,
              totalUsers: controller.totalAdmins,
              selectedCountry: controller.selectedCountry.value,
              onSelected: controller.setSelectedCountry,
            ),
          );
        }),

        const SizedBox(height: 10),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CustomCircularProgressIndicator(
                  height: 30,
                  width: 30,
                  color: AppColors.primary,
                ),
              );
            }

            if (controller.loadError.value != null) {
              return _MessageState(
                message: controller.loadError.value!,
                action: TextButton(
                  onPressed: controller.loadAdmins,
                  child: const AppText(
                    text: 'Retry',
                    size: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              );
            }

            final admins = controller.filteredAdmins;
            if (admins.isEmpty) {
              final bool isFiltered = controller.isSearchActive.value;
              return EmptyStateWidget(
                title: isFiltered
                    ? 'No Matching Admins'
                    : 'No Administrators Found',
                message: isFiltered
                    ? 'No administrator accounts match your search or filters.'
                    : 'There are currently no registered administrator accounts.',
                icon: isFiltered
                    ? FontAwesomeIcons.magnifyingGlass
                    : FontAwesomeIcons.userShield,
                actionLabel: isFiltered ? 'Clear filters' : null,
                onAction: isFiltered ? controller.clearAdminSearch : null,
              );
            }

            return ListView.builder(
              itemCount: admins.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index) => _buildAdmin(
                context,
                admins[index],
                key: ValueKey(admins[index].id),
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

  Widget _buildAdmin(
    BuildContext context,
    AdminModel admin, {
    required Key key,
  }) {
    final isCurrentAdmin = admin.id == controller.currentAdminId;
    final tabAccess = admin.isSuperAdmin
        ? 'All tabs'
        : admin.accessibleTabs.isEmpty
            ? 'No tabs assigned'
            : admin.accessibleTabs.map((tab) => tab.displayName).join(', ');
    final details = <String, String>{
      'Account Type': admin.accountType.displayName,
      'Tab Access': tabAccess,
      'Registration Country': admin.country?.trim().isNotEmpty == true
          ? admin.country!.trim()
          : 'Not specified',
      'Country Access': admin.isSuperAdmin
          ? 'All countries'
          : admin.assignedCountries.isNotEmpty
              ? admin.assignedCountries.join(', ')
              : (admin.country?.trim().isNotEmpty == true
                  ? '${admin.country!.trim()} (registration fallback)'
                  : 'No country access'),
      if (admin.approvedBySuperAdminId?.isNotEmpty ?? false)
        'Approved By': admin.approvedBySuperAdminId!,
      if (admin.createdAt != null)
        'Created At': admin.createdAt!.toLocal().toString(),
      if (admin.updatedAt != null)
        'Updated At': admin.updatedAt!.toLocal().toString(),
      if (isCurrentAdmin) 'Note': 'This is your current account.',
    };

    return Obx(
      () => UsersExpandableWidget(
        key: key,
        userName: admin.username.isEmpty ? admin.email : admin.username,
        userId: admin.id,
        userRole: admin.accountType.displayName,
        status: admin.isApproved ? 'Approved' : 'Pending',
        email: admin.email,
        imageUrl: admin.displayPhoto,
        additionalDetails: details,
        isApproved: admin.isApproved,
        isLoading: controller.updatingAdminIds.contains(admin.id),
        showActionButtons: controller.canManageAdmins.value &&
            (admin.email.trim().isNotEmpty || !isCurrentAdmin),
        customActions: [
          if (admin.email.trim().isNotEmpty && controller.canManageAdmins.value)
            CustomAppButton(
              title: 'Send reset link',
              isLoading: controller.sendingPasswordResetIds.contains(admin.id),
              onTap: () => controller.sendPasswordResetLink(
                admin.id,
                admin.email,
              ),
            ),
          if (!isCurrentAdmin && controller.canManageAdmins.value)
            CustomAppButton(
              title: admin.isApproved ? 'Manage Access' : 'Review & Approve',
              isLoading: controller.updatingAdminIds.contains(admin.id),
              onTap: () => _openAccessReview(context, admin),
            ),
          if (!isCurrentAdmin &&
              admin.isAdmin &&
              controller.canManageAdmins.value)
            CustomAppButton(
              title: 'Manage Countries',
              isLoading: controller.updatingAdminIds.contains(admin.id),
              onTap: () => _openAccessReview(context, admin),
            ),
        ],
      ),
    );
  }

  void _openAccessReview(BuildContext context, AdminModel admin) {
    controller.prepareAccessReview(admin);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AdminAccessDialog(controller: controller, admin: admin),
    );
  }
}

class _AdminAccessDialog extends StatelessWidget {
  const _AdminAccessDialog({
    required this.controller,
    required this.admin,
  });

  final AdminsController controller;
  final AdminModel admin;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSuperAdmin =
          controller.draftAccountType.value == AccountType.superAdmin;
      final isSaving = controller.updatingAdminIds.contains(admin.id);
      final isApproved = controller.draftIsApproved.value;
      final title =
          admin.isApproved ? 'Manage administrator' : 'Review administrator';
      final saveLabel = isApproved
          ? admin.isApproved
              ? 'Save changes'
              : 'Approve & save'
          : admin.isApproved
              ? 'Revoke approval'
              : 'Select approval to continue';

      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: AppColors.surface,
        elevation: 18,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: FaIcon(
                          FontAwesomeIcons.userShield,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            text: title,
                            size: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          const SizedBox(height: 3),
                          const AppText(
                            text: 'Set role and dashboard permissions',
                            size: 12,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _AdminStatusBadge(isApproved: admin.isApproved),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE9E9EC)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 21,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.1),
                              child: AppText(
                                text: (admin.username.isEmpty
                                            ? admin.email
                                            : admin.username)
                                        .trim()
                                        .isEmpty
                                    ? 'A'
                                    : (admin.username.isEmpty
                                            ? admin.email
                                            : admin.username)
                                        .trim()
                                        .substring(0, 1)
                                        .toUpperCase(),
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    text: admin.username.isEmpty
                                        ? admin.email
                                        : admin.username,
                                    fontWeight: FontWeight.w700,
                                    size: 14,
                                  ),
                                  if (admin.username.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    AppText(
                                      text: admin.email,
                                      color: AppColors.textSecondary,
                                      size: 12,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      const _AdminDialogSectionTitle(
                        title: 'Approval',
                        subtitle:
                            'Approval is required before access is granted.',
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: isApproved
                            ? const Color(0xFFF0F8F1)
                            : const Color(0xFFF7F7F8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isApproved
                                ? const Color(0xFFD4EAD6)
                                : const Color(0xFFE9E9EC),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          value: isApproved,
                          onChanged:
                              isSaving ? null : controller.setDraftApproval,
                          activeThumbColor: AppColors.primary,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          title: const AppText(
                            text: 'Approve this administrator',
                            fontWeight: FontWeight.w600,
                            size: 14,
                          ),
                          subtitle: AppText(
                            text: isApproved
                                ? 'This account is approved.'
                                : 'This account remains pending.',
                            color: AppColors.textSecondary,
                            size: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const _AdminDialogSectionTitle(
                        title: 'Account role',
                        subtitle: 'Choose the administrator permission level.',
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _AdminRoleChoice(
                            title: 'Admin',
                            subtitle: 'Choose specific tabs',
                            icon: FontAwesomeIcons.userGear,
                            selected: controller.draftAccountType.value ==
                                AccountType.admin,
                            onSelected: isSaving
                                ? null
                                : () => controller
                                    .setDraftAccountType(AccountType.admin),
                          ),
                          _AdminRoleChoice(
                            title: 'Super Admin',
                            subtitle: 'Access to every tab',
                            icon: FontAwesomeIcons.shieldHalved,
                            selected: isSuperAdmin,
                            onSelected: isSaving
                                ? null
                                : () => controller.setDraftAccountType(
                                      AccountType.superAdmin,
                                    ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _AdminDialogSectionTitle(
                        title: 'Country access',
                        subtitle: isSuperAdmin
                            ? 'Super Admins have unrestricted country access.'
                            : 'Choose additional countries or clear assignments '
                                'to use the registration country.',
                      ),
                      const SizedBox(height: 12),
                      if (isSuperAdmin)
                        const _AdminInfoNotice(
                          message:
                              'Country assignments do not apply to Super Admins.',
                        )
                      else
                        _AdminCountryAssignmentSection(
                          controller: controller,
                          admin: admin,
                        ),
                      const SizedBox(height: 22),
                      _AdminDialogSectionTitle(
                        title: 'Dashboard access',
                        subtitle: isSuperAdmin
                            ? 'Super Admins automatically have all access.'
                            : '${controller.selectedTabs.length} of '
                                '${AdminTab.values.length} tabs selected',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: AdminTab.values.map((tab) {
                          final hasAccess = isSuperAdmin ||
                              controller.selectedTabs.contains(tab);
                          return _AdminTabChip(
                            label: tab.displayName,
                            icon: _adminTabIcon(tab),
                            selected: hasAccess,
                            onSelected: isSuperAdmin || isSaving
                                ? null
                                : (selected) =>
                                    controller.setTabAccess(tab, selected),
                          );
                        }).toList(),
                      ),
                      if (!isSuperAdmin && controller.selectedTabs.isEmpty) ...[
                        const SizedBox(height: 12),
                        const _AdminInfoNotice(
                          message: 'No tabs selected. This Admin will not see '
                              'dashboard sections until access is assigned.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed:
                          isSaving ? null : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      child: const AppText(
                        text: 'Cancel',
                        color: AppColors.textSecondary,
                        size: 14,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: isSaving || (!isApproved && !admin.isApproved)
                          ? null
                          : () async {
                              final saved =
                                  await controller.saveAdminAccess(admin);
                              if (saved) Navigator.of(context).pop();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.surface,
                        disabledBackgroundColor:
                            AppColors.primary.withValues(alpha: 0.35),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.surface,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FaIcon(
                                  isApproved
                                      ? FontAwesomeIcons.check
                                      : FontAwesomeIcons.ban,
                                  size: 14,
                                  color: AppColors.surface,
                                ),
                                const SizedBox(width: 8),
                                AppText(
                                  text: saveLabel,
                                  color: AppColors.surface,
                                  fontWeight: FontWeight.w600,
                                  size: 14,
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  FaIconData _adminTabIcon(AdminTab tab) {
    switch (tab) {
      case AdminTab.analytics:
        return FontAwesomeIcons.chartLine;
      case AdminTab.users:
        return FontAwesomeIcons.users;
      case AdminTab.hospital:
        return FontAwesomeIcons.hospital;
      case AdminTab.approval:
        return FontAwesomeIcons.bell;
      case AdminTab.contents:
        return FontAwesomeIcons.fileLines;
    }
  }
}

class _AdminCountryAssignmentSection extends StatefulWidget {
  const _AdminCountryAssignmentSection({
    required this.controller,
    required this.admin,
  });

  final AdminsController controller;
  final AdminModel admin;

  @override
  State<_AdminCountryAssignmentSection> createState() =>
      _AdminCountryAssignmentSectionState();
}

class _AdminCountryAssignmentSectionState
    extends State<_AdminCountryAssignmentSection> {
  final TextEditingController _searchController = TextEditingController();
  late final List<Country> _countries;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _countries = CountryService().getAll()
      ..sort(
        (first, second) =>
            first.name.toLowerCase().compareTo(second.name.toLowerCase()),
      );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countries = _countries.where((country) {
      return country.name.toLowerCase().contains(_searchQuery);
    }).toList();

    return Obx(() {
      final assignments = widget.controller.draftAssignedCountries;
      final registrationCountry = widget.admin.country?.trim() ?? '';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE9E9EC)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  text: 'REGISTRATION COUNTRY',
                  size: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 5),
                AppText(
                  text: registrationCountry.isEmpty
                      ? 'Not specified'
                      : registrationCountry,
                  size: 13,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() => _searchQuery = value.trim().toLowerCase());
            },
            decoration: InputDecoration(
              hintText: 'Search available countries',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              AppText(
                text: '${assignments.length} '
                    '${assignments.length == 1 ? 'country' : 'countries'} selected',
                size: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              const Spacer(),
              TextButton(
                onPressed: assignments.isEmpty
                    ? null
                    : widget.controller.clearCountryAssignments,
                child: const AppText(
                  text: 'Clear all',
                  size: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE9E9EC)),
            ),
            child: countries.isEmpty
                ? const EmptyStateWidget(
                    message: 'No matching countries',
                    icon: FontAwesomeIcons.earthAfrica,
                    compact: true,
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: countries.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final country = countries[index];
                      final isSelected = assignments.any(
                        (assigned) => AdminModel.countryMatches(
                          assigned,
                          country.name,
                        ),
                      );

                      return CheckboxListTile(
                        value: isSelected,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColors.primary,
                        title: Row(
                          children: [
                            Text(
                              countryFlag(country.countryCode),
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AppText(
                                text: country.name,
                                size: 13,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        onChanged: (selected) {
                          widget.controller.setCountryAssignment(
                            country.name,
                            selected ?? false,
                          );
                        },
                      );
                    },
                  ),
          ),
          if (assignments.isEmpty) ...[
            const SizedBox(height: 10),
            _AdminInfoNotice(
              message: registrationCountry.isEmpty
                  ? 'No assignments and no registration country means no country access.'
                  : 'Assignments are cleared. This admin will use $registrationCountry.',
            ),
          ],
        ],
      );
    });
  }
}

class _AdminDialogSectionTitle extends StatelessWidget {
  const _AdminDialogSectionTitle({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: title,
          size: 16,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: 3),
        AppText(
          text: subtitle,
          size: 12,
          color: AppColors.textSecondary,
        ),
      ],
    );
  }
}

class _AdminStatusBadge extends StatelessWidget {
  const _AdminStatusBadge({required this.isApproved});

  final bool isApproved;

  @override
  Widget build(BuildContext context) {
    final color = isApproved ? const Color(0xFF2E7D32) : AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        text: isApproved ? 'Approved' : 'Pending',
        color: color,
        size: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _AdminRoleChoice extends StatelessWidget {
  const _AdminRoleChoice({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final String subtitle;
  final FaIconData icon;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return InkWell(
      onTap: onSelected,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.07)
              : const Color(0xFFF7F7F8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.5)
                : const Color(0xFFE4E4E7),
          ),
        ),
        child: Row(
          children: [
            FaIcon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: title,
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    size: 14,
                  ),
                  const SizedBox(height: 2),
                  AppText(
                    text: subtitle,
                    color: AppColors.textSecondary,
                    size: 11,
                  ),
                ],
              ),
            ),
            if (selected)
              const FaIcon(
                FontAwesomeIcons.circleCheck,
                color: AppColors.primary,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminInfoNotice extends StatelessWidget {
  const _AdminInfoNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF2E1B8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FaIcon(
            FontAwesomeIcons.circleInfo,
            size: 18,
            color: Color(0xFF986C0B),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppText(
              text: message,
              color: const Color(0xFF725208),
              size: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(text: message, size: 16),
          if (action != null) ...[
            const SizedBox(height: 8),
            action!,
          ],
        ],
      ),
    );
  }
}

class _AdminTabChip extends StatelessWidget {
  const _AdminTabChip({
    required this.label,
    required this.icon,
    required this.selected,
    this.onSelected,
  });

  final String label;
  final FaIconData icon;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.1)
          : const Color(0xFFF7F7F8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.35)
              : const Color(0xFFE4E4E7),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelected != null ? () => onSelected!(!selected) : null,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                icon,
                size: 14,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
