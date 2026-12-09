import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/country_distribution_chart.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_circular_progress_indicator.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/empty_state_widget.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('adapts to a narrow screen and the active theme',
      (WidgetTester tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final size in [
      const Size(320, 640),
      const Size(768, 1024),
      const Size(1440, 900),
    ]) {
      await tester.binding.setSurfaceSize(size);
      for (final brightness in [Brightness.light, Brightness.dark]) {
        final colorScheme = ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: brightness,
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: brightness,
              colorScheme: colorScheme,
            ),
            home: const Scaffold(
              body: EmptyStateWidget(
                title: 'No users found',
                message: 'Try adjusting your search filters.',
                icon: FontAwesomeIcons.users,
              ),
            ),
          ),
        );

        expect(find.text('No users found'), findsOneWidget);
        expect(find.text('Try adjusting your search filters.'), findsOneWidget);
        expect(find.byType(FaIcon), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('country chart keeps loading and errors distinct from empty',
      (WidgetTester tester) async {
    var retryCount = 0;

    Widget chart({
      bool isLoading = false,
      String? loadError,
      VoidCallback? onRetry,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: CountryDistributionChart(
            mothersData: const [],
            healthProfessionalsData: const [],
            adminsData: const [],
            isLoading: isLoading,
            loadError: loadError,
            onRetry: onRetry,
          ),
        ),
      );
    }

    await tester.pumpWidget(chart(isLoading: true));
    expect(find.byType(EmptyStateWidget), findsNothing);
    expect(find.byType(CustomCircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      chart(
        loadError: 'Analytics could not be loaded.',
        onRetry: () => retryCount++,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(EmptyStateWidget), findsNothing);
    expect(find.text('Analytics could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retryCount, 1);

    await tester.pumpWidget(chart());
    await tester.pumpAndSettle();
    expect(find.byType(EmptyStateWidget), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
