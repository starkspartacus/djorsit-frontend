import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:djorsit/app/app.dart';
import 'package:djorsit/features/auth/auth_controller.dart';
import 'package:djorsit/offline/offline_providers.dart';

/// Auth factice pour les tests (évite flutter_secure_storage au bootstrap).
class _TestAuthController extends AuthController {
  @override
  AuthState build() => AuthState.unauthenticated;
}

void main() {
  testWidgets('L\'application démarre et affiche l\'onboarding sans session',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(_TestAuthController.new),
          connectivityProvider.overrideWith((ref) async* {
            yield true;
          }),
          pendingSyncCountProvider.overrideWith((ref) async => 0),
        ],
        child: const DjorsitApp(),
      ),
    );
    expect(find.byType(MaterialApp), findsOneWidget);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Bienvenue sur DjorsiT'), findsOneWidget);
  });
}
