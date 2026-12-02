import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:material_ui/material_ui.dart';
import '../../shared/model/emergency_assessment_model.dart';
import '../../shared/model/mothers_model.dart';
import '../../shared/widgets/app_text.dart';
import '../../shared/widgets/custom_circle_avatar_widget.dart';
import '../../shared/widgets/custom_responsive_builder.dart';
import '../../shared/widgets/dash_board_section_widget.dart';
import '../../shared/widgets/custom_search_text_field.dart';
import '../../shared/widgets/custom_circular_progress_indicator.dart';
import '../../shared/widgets/statistics_card_widget.dart';
import '../../shared/widgets/copy_to_clipboard_widget.dart';
import 'emergency_assessments_controller.dart';

class EmergencyAssessmentPage extends GetView<EmergencyAssessmentsController> {
  const EmergencyAssessmentPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomResponsiveBuilder(
      builder: (context, _) {
        return Column(
          children: [
            const SizedBox(height: 24),
            DashBoardSectionWidget(
              title: 'Emergency Assessments',
              subtitle: 'Review patient reports and update their status',
              icon: FontAwesomeIcons.triangleExclamation,
              child: _buildContent(context),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = screenWidth < 600
        ? (screenWidth - 92) / 2
        : screenWidth < 1000
            ? 190.0
            : 210.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Obx(
          () => Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              SizedBox(
                width: cardWidth,
                child: StatisticsCardWidget(
                  title: 'Total reports',
                  value: controller.totalCount,
                  subtitle: 'All patient reports',
                  icon: FontAwesomeIcons.fileMedical,
                  accentColor: AppColors.primary,
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: StatisticsCardWidget(
                  title: 'Urgent',
                  value: controller.urgentCount,
                  subtitle: 'Marked as emergency',
                  icon: FontAwesomeIcons.triangleExclamation,
                  accentColor: const Color(0xFFDC2626),
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: StatisticsCardWidget(
                  title: 'Pending review',
                  value: controller.pendingCount,
                  subtitle: 'Waiting for review',
                  icon: FontAwesomeIcons.clock,
                  accentColor: const Color(0xFFD97706),
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: StatisticsCardWidget(
                  title: 'Resolved',
                  value: controller.resolvedCount,
                  subtitle: 'Marked as resolved',
                  icon: FontAwesomeIcons.circleCheck,
                  accentColor: const Color(0xFF15803D),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        CustomSearchTextField(
          fieldTitle: 'patient, phone, or concern',
          controller: controller.searchController,
          onChanged: controller.setSearchQuery,
        ),
        const SizedBox(height: 14),
        Obx(
          () => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip('All', 'All'),
              _buildFilterChip('Pending', 'pending_review'),
              _buildFilterChip('In progress', 'in_progress'),
              _buildFilterChip('Resolved', 'resolved'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Obx(() => _buildAssessmentList(context)),
      ],
    );
  }

  Widget _buildFilterChip(String label, String status) {
    final selected = controller.selectedStatusFilter.value == status;
    return InkWell(
      onTap: () => controller.setStatusFilter(status),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.1)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        child: AppText(
          text: label,
          size: 12,
          color: selected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          maxLines: 1,
        ),
      ),
    );
  }

  Widget _buildAssessmentList(BuildContext context) {
    if (controller.isLoading.value) {
      return const SizedBox(
        height: 320,
        child: Center(
          child: CustomCircularProgressIndicator(
            color: AppColors.primary,
            width: 28,
            height: 28,
          ),
        ),
      );
    }

    if (controller.loadError.value != null && controller.assessments.isEmpty) {
      return SizedBox(
        height: 260,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(
                FontAwesomeIcons.circleExclamation,
                color: AppColors.primary,
                size: 28,
              ),
              const SizedBox(height: 12),
              AppText(
                text: controller.loadError.value!,
                color: AppColors.textSecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: controller.retryLoading,
                child: const AppText(
                  text: 'Try again',
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final items = controller.filteredAssessments;
    if (items.isEmpty) {
      final hasFilters = controller.searchQuery.value.trim().isNotEmpty ||
          controller.selectedStatusFilter.value != 'All';
      return SizedBox(
        height: 260,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(
                hasFilters
                    ? FontAwesomeIcons.magnifyingGlass
                    : FontAwesomeIcons.heartPulse,
                color: AppColors.textSecondary.withValues(alpha: 0.55),
                size: 28,
              ),
              const SizedBox(height: 12),
              AppText(
                text: hasFilters
                    ? 'No reports match your search.'
                    : 'No emergency reports yet.',
                color: AppColors.textSecondary,
                textAlign: TextAlign.center,
              ),
              if (hasFilters) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: controller.clearFilters,
                  child: const AppText(
                    text: 'Clear filters',
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final listHeight =
        (MediaQuery.sizeOf(context).height * 0.62).clamp(320.0, 620.0);
    return SizedBox(
      height: listHeight,
      child: ListView.separated(
        itemCount: items.length,
        padding: const EdgeInsets.only(bottom: 8),
        itemBuilder: (context, index) =>
            _buildAssessmentCard(context, items[index]),
        separatorBuilder: (context, index) => const SizedBox(height: 12),
      ),
    );
  }

  Widget _buildAssessmentCard(
    BuildContext context,
    EmergencyAssessmentModel assessment,
  ) {
    final mother = controller.userFor(assessment);
    final patientName = _patientName(assessment, mother);
    final status = assessment.status?.trim().isNotEmpty == true
        ? assessment.status!.trim()
        : 'pending_review';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: assessment.isEmergency == true
              ? const Color(0xFFFECACA)
              : AppColors.border.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Row(
              children: [
                CustomCircleAvatarWidget(
                  imageUrl: mother?.profileImage,
                  radius: 25,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppText(
                              text: patientName,
                              size: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                              maxLines: 1,
                            ),
                          ),
                          if (patientName.trim().isNotEmpty)
                            CopyToClipboardButton(
                              value: patientName,
                              label: 'patient name',
                              iconSize: 13,
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Expanded(
                            child: AppText(
                              text:
                                  'Patient  •  ${_shortId(assessment.userId)}',
                              size: 11,
                              color: AppColors.textSecondary,
                              maxLines: 1,
                            ),
                          ),
                          if (assessment.userId?.trim().isNotEmpty == true)
                            CopyToClipboardButton(
                              value: assessment.userId!,
                              label: 'user ID',
                              iconSize: 12,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusControl(assessment, status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (assessment.isEmergency == true)
                  _buildTag(
                    'Urgent',
                    const Color(0xFFB91C1C),
                    const Color(0xFFFEF2F2),
                    FontAwesomeIcons.triangleExclamation,
                  ),
                if (assessment.timestamp != null)
                  _buildTag(
                    _formatDate(assessment.timestamp!),
                    AppColors.textSecondary,
                    Colors.grey.shade100,
                    FontAwesomeIcons.calendar,
                  ),
              ],
            ),
          ),
          if (mother != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _buildPatientInformation(mother),
            ),
          ],
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: _buildPrioritySymptoms(assessment),
          ),
          if ((assessment.otherConcerns ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _buildOtherConcern(assessment.otherConcerns!.trim()),
            ),
          ],
          const SizedBox(height: 10),
          Material(
            color: Colors.transparent,
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 18),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                iconColor: AppColors.primary,
                collapsedIconColor: AppColors.textSecondary,
                title: const AppText(
                  text: 'View reported symptoms',
                  size: 12,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                ),
                children: [
                  _buildAllSymptoms(assessment),
                  if (mother != null) ...[
                    const SizedBox(height: 14),
                    _buildAdditionalPatientDetails(mother),
                  ],
                  const SizedBox(height: 12),
                  _buildCaseId(assessment.id),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusControl(
    EmergencyAssessmentModel assessment,
    String currentStatus,
  ) {
    final value = currentStatus;
    final statusOptions =
        EmergencyAssessmentsController.statuses.contains(value)
            ? EmergencyAssessmentsController.statuses
            : [value, ...EmergencyAssessmentsController.statuses];

    return Obx(() {
      final isUpdating = controller.updatingIds.contains(assessment.id);
      if (isUpdating) {
        return const Padding(
          padding: EdgeInsets.all(10),
          child: CustomCircularProgressIndicator(
            color: AppColors.primary,
            width: 18,
            height: 18,
          ),
        );
      }

      final statusColor = _statusColor(value);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: statusColor.withValues(alpha: 0.2)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            borderRadius: BorderRadius.circular(14),
            dropdownColor: Colors.white,
            elevation: 8,
            menuMaxHeight: 240,
            icon: const FaIcon(
              FontAwesomeIcons.chevronDown,
              size: 10,
              color: AppColors.textSecondary,
            ),
            selectedItemBuilder: (context) => statusOptions
                .map(
                  (status) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _statusColor(status),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      AppText(
                        text: controller.statusLabel(status),
                        size: 11,
                        color: _statusColor(status),
                        fontWeight: FontWeight.w700,
                        maxLines: 1,
                      ),
                    ],
                  ),
                )
                .toList(growable: false),
            items: statusOptions
                .map(
                  (status) => DropdownMenuItem<String>(
                    value: status,
                    child: SizedBox(
                      width: 155,
                      child: Row(
                        children: [
                          FaIcon(
                            _statusIcon(status),
                            size: 13,
                            color: _statusColor(status),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppText(
                              text: controller.statusLabel(status),
                              size: 12,
                              color: AppColors.textPrimary,
                              fontWeight: status == value
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              maxLines: 1,
                            ),
                          ),
                          if (status == value)
                            FaIcon(
                              FontAwesomeIcons.check,
                              size: 11,
                              color: _statusColor(status),
                            ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (status) {
              if (status != null) controller.updateStatus(assessment, status);
            },
          ),
        ),
      );
    });
  }

  Widget _buildPatientInformation(MothersModel mother) {
    final location = [
      mother.cityValue,
      mother.stateValue,
      mother.countryValue,
    ].where((part) => part.trim().isNotEmpty).join(', ');

    return Wrap(
      spacing: 18,
      runSpacing: 9,
      children: [
        if (mother.phoneNumber.trim().isNotEmpty)
          _buildContactItem(
            FontAwesomeIcons.phone,
            mother.phoneNumber,
            'phone number',
          ),
        if (mother.email.trim().isNotEmpty)
          _buildContactItem(
            FontAwesomeIcons.envelope,
            mother.email,
            'email address',
          ),
        if (location.isNotEmpty)
          _buildContactItem(
            FontAwesomeIcons.locationDot,
            location,
            'location',
          ),
      ],
    );
  }

  Widget _buildPrioritySymptoms(EmergencyAssessmentModel assessment) {
    final symptoms = _prioritySymptoms(assessment);
    if (symptoms.isEmpty) {
      return Row(
        children: [
          const FaIcon(
            FontAwesomeIcons.circleInfo,
            size: 13,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: AppText(
              text: assessment.isEmergency == true
                  ? 'Marked urgent; no priority symptom details were provided.'
                  : 'No priority symptoms reported.',
              size: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: symptoms
          .map(
            (symptom) => _buildTag(
              symptom,
              const Color(0xFFB91C1C),
              const Color(0xFFFEF2F2),
              FontAwesomeIcons.heartPulse,
            ),
          )
          .toList(growable: false),
    );
  }

  Widget _buildAllSymptoms(EmergencyAssessmentModel assessment) {
    final symptoms = _allSymptoms(assessment);
    if (symptoms.isEmpty) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: AppText(
          text: 'No symptoms were recorded.',
          size: 12,
          color: AppColors.textSecondary,
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: symptoms
            .map(
              (symptom) => _buildTag(
                symptom,
                AppColors.textPrimary,
                Colors.grey.shade100,
                FontAwesomeIcons.circleDot,
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  Widget _buildOtherConcern(String concern) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FaIcon(
            FontAwesomeIcons.commentMedical,
            size: 14,
            color: Color(0xFFB45309),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: AppText(
              text: concern,
              size: 12,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalPatientDetails(MothersModel mother) {
    final details = <String>[
      if (mother.dateOfBirth.trim().isNotEmpty)
        'Date of birth: ${mother.dateOfBirth}',
      if (mother.hospital.trim().isNotEmpty)
        'Hospital: ${mother.hospital.trim()}',
      if (mother.address.trim().isNotEmpty) 'Address: ${mother.address.trim()}',
    ];
    if (details.isEmpty) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.centerLeft,
      child: AppText(
        text: details.join('\n'),
        size: 11,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildCaseId(String id) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            text: 'Case ID: $id',
            size: 10,
            color: AppColors.textSecondary,
          ),
          CopyToClipboardButton(
            value: id,
            label: 'case ID',
            iconSize: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(FaIconData icon, String text, String copyLabel) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 7),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 250),
          child: AppText(
            text: text,
            size: 11,
            color: AppColors.textSecondary,
            maxLines: 1,
          ),
        ),
        const SizedBox(width: 4),
        CopyToClipboardButton(
          value: text,
          label: copyLabel,
          iconSize: 12,
        ),
      ],
    );
  }

  Widget _buildTag(
    String text,
    Color textColor,
    Color backgroundColor,
    FaIconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, size: 10, color: textColor),
          const SizedBox(width: 6),
          AppText(
            text: text,
            size: 10,
            color: textColor,
            fontWeight: FontWeight.w600,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  String _patientName(
    EmergencyAssessmentModel assessment,
    MothersModel? mother,
  ) {
    final fullName = mother?.fullName.trim() ?? '';
    if (fullName.isNotEmpty) return fullName;
    final recordedName = assessment.patientName?.trim() ?? '';
    return recordedName.isNotEmpty ? recordedName : 'Patient';
  }

  String _shortId(String? userId) {
    if (userId == null || userId.isEmpty) return 'ID unavailable';
    return userId.length <= 12
        ? userId
        : '${userId.substring(0, 6)}…${userId.substring(userId.length - 4)}';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final localDate = date.toLocal();
    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');
    final period = localDate.hour >= 12 ? 'PM' : 'AM';
    return '${months[localDate.month - 1]} ${localDate.day}, ${localDate.year}  •  $hour:$minute $period';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'resolved':
        return const Color(0xFF15803D);
      case 'in_progress':
        return const Color(0xFF1D4ED8);
      default:
        return const Color(0xFFB45309);
    }
  }

  FaIconData _statusIcon(String status) {
    switch (status) {
      case 'resolved':
        return FontAwesomeIcons.circleCheck;
      case 'in_progress':
        return FontAwesomeIcons.arrowsRotate;
      case 'pending_review':
        return FontAwesomeIcons.clock;
      default:
        return FontAwesomeIcons.circleQuestion;
    }
  }

  List<String> _prioritySymptoms(EmergencyAssessmentModel assessment) {
    return [
      if (assessment.hasVaginalBleeding == true) 'Vaginal bleeding',
      if (assessment.babyStoppedMoving == true) 'Baby stopped moving',
      if (assessment.hasFluidLoss == true) 'Fluid loss',
      if (assessment.hasContractions == true) 'Contractions',
    ];
  }

  List<String> _allSymptoms(EmergencyAssessmentModel assessment) {
    return [
      if (assessment.hasVaginalBleeding == true) 'Vaginal bleeding',
      if (assessment.hasVaginalBleeding == true &&
          assessment.bleedingAmount?.trim().isNotEmpty == true)
        'Bleeding: ${assessment.bleedingAmount}',
      if (assessment.babyStoppedMoving == true) 'Baby stopped moving',
      if (assessment.hasFluidLoss == true) 'Fluid loss',
      if (assessment.hasFluidLoss == true &&
          assessment.fluidAmount?.trim().isNotEmpty == true)
        'Fluid amount: ${assessment.fluidAmount}',
      if (assessment.hasContractions == true) 'Contractions',
      if (assessment.hasContractions == true &&
          assessment.contractionType?.trim().isNotEmpty == true)
        'Contractions: ${assessment.contractionType}',
      if (assessment.hasFever == true) 'Fever',
      if (assessment.hasHeadache == true) 'Headache',
      if (assessment.hasHeadache == true &&
          assessment.headacheSeverity?.trim().isNotEmpty == true)
        'Headache: ${assessment.headacheSeverity}',
      if (assessment.hasNumbness == true) 'Numbness',
      if (assessment.hasSwollenLegs == true) 'Swollen legs',
      if (assessment.hasBurningUrination == true) 'Burning when urinating',
      if (assessment.hasCough == true) 'Cough',
      if (assessment.hasCough == true && assessment.coughDays != null)
        'Cough: ${assessment.coughDays} days',
      if (assessment.hasCough == true &&
          assessment.coughTiming?.trim().isNotEmpty == true)
        'Cough timing: ${assessment.coughTiming}',
      if (assessment.hasDiarrhea == true) 'Diarrhea',
      if (assessment.hasDiarrhea == true && assessment.diarrheadays != null)
        'Diarrhea: ${assessment.diarrheadays} days',
      if (assessment.hasDiarrhea == true &&
          assessment.diarrheaFrequency != null)
        'Diarrhea frequency: ${assessment.diarrheaFrequency}',
      if (assessment.hasVaginalDischarge == true) 'Vaginal discharge',
      if (assessment.hasVaginalDischarge == true &&
          assessment.dischargeDuration?.trim().isNotEmpty == true)
        'Discharge: ${assessment.dischargeDuration}',
    ];
  }
}
