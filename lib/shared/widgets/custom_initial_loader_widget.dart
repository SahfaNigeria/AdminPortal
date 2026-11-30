import 'package:material_ui/material_ui.dart';
import '../../core/theme/colors.dart';
import 'custom_circular_progress_indicator.dart';

class CustomInitialLoaderWidget extends StatelessWidget {
  const CustomInitialLoaderWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        child: CustomCircularProgressIndicator(
          height: 28,
          width: 28,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
