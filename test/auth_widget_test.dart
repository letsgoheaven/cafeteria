import 'package:cafeteria/data/sample_menu_data.dart';
import 'package:cafeteria/screens/menu_list_screen.dart';
import 'package:cafeteria/services/app_auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows Google login action when signed out', (tester) async {
    await tester.pumpWidget(
      _menuScreenWithAuth(_FakeAuthService(Stream<AppAuthUser?>.value(null))),
    );

    expect(find.text('Google login'), findsOneWidget);
  });

  testWidgets('shows current user and sign-out action when signed in', (
    tester,
  ) async {
    await tester.pumpWidget(
      _menuScreenWithAuth(
        _FakeAuthService(
          Stream<AppAuthUser?>.value(
            const AppAuthUser(uid: '1', email: 'student@example.com'),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('student@example.com'), findsOneWidget);
    expect(find.byTooltip('Sign out'), findsOneWidget);
  });

  testWidgets('shows a SnackBar when Google login fails', (tester) async {
    await tester.pumpWidget(
      _menuScreenWithAuth(
        _FakeAuthService(
          Stream<AppAuthUser?>.value(null),
          signInError: const AuthException('Firebase config is missing.'),
        ),
      ),
    );

    await tester.tap(find.text('Google login'));
    await tester.pump();

    expect(find.text('Firebase config is missing.'), findsOneWidget);
  });

  test('disabled auth service reports missing Firebase config', () async {
    await expectLater(
      const DisabledAuthService().signInWithGoogle(),
      throwsA(isA<AuthException>()),
    );
  });
}

Widget _menuScreenWithAuth(AppAuthService authService) {
  return MaterialApp(
    home: MenuListScreen(
      date: SampleMenuData.date,
      cafeteriaGroups: SampleMenuData.cafeteriaGroups,
      authService: authService,
      currentTime: DateTime(2026, 5, 20, 11),
    ),
  );
}

class _FakeAuthService implements AppAuthService {
  const _FakeAuthService(this.authStateChanges, {this.signInError});

  @override
  final Stream<AppAuthUser?> authStateChanges;

  final Object? signInError;

  @override
  Future<void> signInWithGoogle() async {
    final error = signInError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> signOut() async {}
}
