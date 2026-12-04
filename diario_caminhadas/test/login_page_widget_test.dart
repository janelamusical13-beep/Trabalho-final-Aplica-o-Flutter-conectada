import 'package:diario_caminhadas/features/auth/auth_service.dart';
import 'package:diario_caminhadas/features/auth/login_page.dart';
import 'package:diario_caminhadas/features/auth/session_view_model.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('renderiza campos de e-mail, senha e botão Entrar', (
    tester,
  ) async {
    final mockAuth = MockFirebaseAuth();
    final authService = AuthService(auth: mockAuth);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SessionViewModel(authService),
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Senha'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Entrar'), findsOneWidget);
  });
}
