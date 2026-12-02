import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_responsive_builder.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class PageNotFound extends StatelessWidget {
  const PageNotFound({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isCompact = sizingInfo.screenSize.width < 800;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: sizingInfo.localWidgetSize.height - 48,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1050),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(
                        sizingInfo.screenSize.width < 600 ? 20 : 40,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.06),
                            blurRadius: 40,
                            offset: const Offset(0, 16),
                          ),
                        ],
                      ),
                      child: isCompact
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildIllustration(isCompact),
                                const SizedBox(height: 32),
                                _buildMessage(context, isCompact),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _buildIllustration(isCompact),
                                ),
                                const SizedBox(width: 48),
                                Expanded(
                                  flex: 6,
                                  child: _buildMessage(context, isCompact),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIllustration(bool isCompact) {
    return Container(
      width: double.infinity,
      height: isCompact ? 230 : 340,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -38,
            right: -24,
            child: _decorationCircle(
                130, AppColors.primary.withValues(alpha: 0.07)),
          ),
          Positioned(
            bottom: -58,
            left: -38,
            child: _decorationCircle(
                170, AppColors.primary.withValues(alpha: 0.06)),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: isCompact ? 62 : 76,
                height: isCompact ? 62 : 76,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: FaIcon(
                    FontAwesomeIcons.compass,
                    color: AppColors.primary,
                    size: isCompact ? 28 : 34,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                text: '404',
                size: isCompact ? 76 : 96,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
              const AppText(
                text: 'PAGE NOT FOUND',
                size: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 2,
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _decorationCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildMessage(BuildContext context, bool isCompact) {
    return Column(
      crossAxisAlignment:
          isCompact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const AppText(
            text: 'OOPS! SOMETHING WENT WRONG',
            size: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: 1,
            maxLines: 1,
          ),
        ),
        const SizedBox(height: 18),
        AppText(
          text: 'Looks like you’ve taken a wrong turn.',
          size: isCompact ? 25 : 32,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          textAlign: isCompact ? TextAlign.center : TextAlign.start,
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        AppText(
          text:
              'The page you’re looking for may have moved, or the link might be out of date. Let’s get you back on track.',
          size: 15,
          color: AppColors.textSecondary,
          textAlign: isCompact ? TextAlign.center : TextAlign.start,
          maxLines: 4,
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: isCompact ? double.infinity : 230,
          child: CustomAppButton(
            title: 'Back to dashboard',
            onTap: () => context.go('/admin/analytics'),
            borderRadius: BorderRadius.circular(10),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FaIcon(
                  FontAwesomeIcons.house,
                  size: 15,
                  color: AppColors.surface,
                ),
                SizedBox(width: 10),
                AppText(
                  text: 'Back to dashboard',
                  size: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.surface,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
