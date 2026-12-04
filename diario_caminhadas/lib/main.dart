import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_service.dart';
import 'features/auth/login_page.dart';
import 'features/auth/session_view_model.dart';
import 'features/caminhadas/caminhada_list_view_model.dart';
import 'features/caminhadas/caminhada_local_source.dart';
import 'features/caminhadas/caminhada_repository.dart';
import 'features/caminhadas/caminhadas_list_page.dart';
import 'features/clima/clima_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const DiarioCaminhadasApp());
}

class DiarioCaminhadasApp extends StatelessWidget {
  const DiarioCaminhadasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => CaminhadaRepository()),
        Provider(create: (_) => CaminhadaLocalSource()),
        Provider(create: (_) => ClimaService()),
        ChangeNotifierProvider(
          create: (ctx) => SessionViewModel(ctx.read<AuthService>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CaminhadaListViewModel(
            repository: ctx.read<CaminhadaRepository>(),
            localSource: ctx.read<CaminhadaLocalSource>(),
            climaService: ctx.read<ClimaService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Diário de Caminhadas',
        theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionViewModel>().user;
    if (user == null) {
      return const LoginPage();
    }
    return CaminhadasListPage(ownerId: user.uid);
  }
}
