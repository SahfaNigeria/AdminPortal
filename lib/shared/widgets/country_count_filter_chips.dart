import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/admin_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/country_format.dart';
import 'package:material_ui/material_ui.dart';

class CountryCountFilterChips extends StatelessWidget {
  const CountryCountFilterChips({
    Key? key,
    required this.countryCounts,
    required this.totalUsers,
    required this.selectedCountry,
    required this.onSelected,
  }) : super(key: key);

  final Map<String, int> countryCounts;
  final int totalUsers;
  final String? selectedCountry;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildChip(
          label: 'All',
          count: totalUsers,
          isSelected: selectedCountry == null,
          onTap: () => onSelected(null),
        ),
        for (final entry in countryCounts.entries)
          _buildChip(
            label: CountryFormat.format(entry.key),
            count: entry.value,
            isSelected: AdminModel.countryMatches(selectedCountry, entry.key),
            onTap: () => onSelected(
              AdminModel.countryMatches(selectedCountry, entry.key)
                  ? null
                  : entry.key,
            ),
          ),
      ],
    );
  }

  Widget _buildChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              text: label,
              size: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
            AppText(
              text: count.toString(),
              size: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
