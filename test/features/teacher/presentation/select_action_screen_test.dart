import 'package:ecoquest/core/constants/action_types.dart';
import 'package:ecoquest/features/teacher/presentation/select_action_screen.dart';
import 'package:ecoquest/features/teacher/providers/teacher_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GoRouter _buildRouter() => GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SelectActionScreen(),
        ),
        GoRoute(
          path: '/teacher/scan',
          builder: (context, state) =>
              const Scaffold(body: Text('ScanScreen')),
        ),
      ],
    );

Widget buildTestWidget({List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(routerConfig: _buildRouter()),
  );
}

void main() {
  group('SelectActionScreen', () {
    testWidgets('renders 3 action cards', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Bawa Tumbler'), findsOneWidget);
      expect(find.text('Sampah Organik'), findsOneWidget);
      expect(find.text('Matikan Listrik'), findsOneWidget);
    });

    testWidgets('shows correct XP values for all actions', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('+10 XP'), findsOneWidget);
      expect(find.text('+5 XP'), findsOneWidget);
      expect(find.text('+8 XP'), findsOneWidget);
    });

    testWidgets('shows page title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Select Action'), findsOneWidget);
    });

    testWidgets('shows Teacher Portal label', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Teacher Portal'), findsOneWidget);
    });

    testWidgets('shows Ready to Scan when no action selected', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Ready to Scan'), findsOneWidget);
    });

    testWidgets('tapping Bawa Tumbler card updates selectedActionProvider',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: _buildRouter()),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(selectedActionProvider), isNull);

      await tester.tap(find.text('Bawa Tumbler'));
      await tester.pump();

      expect(
        container.read(selectedActionProvider),
        ActionType.bawaTumbler,
      );
    });

    testWidgets('tapping Sampah Organik card updates selectedActionProvider',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: _buildRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sampah Organik'));
      await tester.pump();

      expect(
        container.read(selectedActionProvider),
        ActionType.sampahOrganik,
      );
    });

    testWidgets('tapping Matikan Listrik card updates selectedActionProvider',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: _buildRouter()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Matikan Listrik'));
      await tester.pump();

      expect(
        container.read(selectedActionProvider),
        ActionType.matikanListrik,
      );
    });
  });
}
