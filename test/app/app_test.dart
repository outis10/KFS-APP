import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs/app/app.dart';
import 'package:kfs/core/config/flavor.dart';
import 'package:kfs/features/app_info/domain/app_info.dart';
import 'package:kfs/features/app_info/presentation/about_screen.dart';
import 'package:kfs/features/app_info/presentation/app_info_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('home navigates to About', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es', 'MX')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          ...baseOverrides(),
          appInfoProvider.overrideWith(
            (ref) async => const AppInfo(
              appName: 'KFS Dev',
              version: '0.1.0',
              buildNumber: '1',
              flavor: Flavor.dev,
              studioBaseUrl: 'http://studio.test',
            ),
          ),
        ],
        child: const KfsApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kalitron Medición'), findsOneWidget);

    await tester.tap(find.text('Acerca de la app'));
    await tester.pumpAndSettle();

    expect(find.text('Acerca de'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);

    // go_router only uses Material pages (transitions, predictive back) when
    // it finds its MaterialApp (package:material_ui) above the router.
    final route = ModalRoute.of(tester.element(find.byType(AboutScreen)))!;
    expect(route.settings, isA<MaterialPage<void>>());
    expect(route.transitionDuration, greaterThan(Duration.zero));
  });
}
