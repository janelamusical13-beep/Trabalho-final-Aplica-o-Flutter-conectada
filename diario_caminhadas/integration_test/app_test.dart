import 'package:diario_caminhadas/features/auth/auth_service.dart';
import 'package:diario_caminhadas/features/auth/login_page.dart';
import 'package:diario_caminhadas/features/auth/session_view_model.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fluxo inicial da tela de login em integração', (tester) async {
    final mockAuth = MockFirebaseAuth();
    final authService = AuthService(auth: mockAuth);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SessionViewModel(authService),
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    await tester.enterText(
      find.byType(TextField).first,
      'aluno@unilavras.edu.br',
    );
    await tester.enterText(find.byType(TextField).last, 'senha123456');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Entrar'));
    await tester.pump();

    expect(find.text('Diário de Caminhadas — Entrar'), findsOneWidget);
  });
}
