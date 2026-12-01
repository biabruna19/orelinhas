import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/demo/demo_backend.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Modo demonstração: os dados ficam salvos no próprio navegador/aparelho
  await DemoBackend.instance.init();

  runApp(
    // ProviderScope é necessário para o Riverpod funcionar
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
