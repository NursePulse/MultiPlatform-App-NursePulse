import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nurse_pulse_app/main.dart';
import 'package:nurse_pulse_app/core/network/dio_client.dart';
import 'package:nurse_pulse_app/core/storage/secure_store.dart';

class EmptySessionStore extends SecureStore {
  @override
  Future<String?> readToken() async => null;

  @override
  Future<Map<String, dynamic>?> readUser() async => null;
}

void main() {
  testWidgets(
    'Sin sesión, la aplicación abre el inicio de sesión en inglés (MOB-02)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            secureStoreProvider.overrideWithValue(EmptySessionStore()),
          ],
          child: const NursePulseApp(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));

      await tester.enterText(find.byType(TextFormField).first, 'a');
      await tester.enterText(find.byType(TextFormField).last, '1234567');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(
        find.text('Username must have 3 to 50 characters.'),
        findsOneWidget,
      );
      expect(
        find.text('Sign-in password must have 8 to 72 characters.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('MOB-05: sign-in links to the Terms and Conditions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [secureStoreProvider.overrideWithValue(EmptySessionStore())],
        child: const NursePulseApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('terms-link')));
    await tester.tap(find.byKey(const ValueKey('terms-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('terms-dialog')), findsOneWidget);
    expect(find.text('Terms and Conditions'), findsWidgets);
    expect(
      find.text('By using NursePulse you accept these Terms and Conditions.'),
      findsOneWidget,
    );
  });
}
