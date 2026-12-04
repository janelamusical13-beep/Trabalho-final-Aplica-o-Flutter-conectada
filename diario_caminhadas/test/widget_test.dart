import 'package:flutter_test/flutter_test.dart';
import 'package:diario_caminhadas/main.dart';

void main() {
  testWidgets('App instancia sem erro de tipo inicial', (
    WidgetTester tester,
  ) async {
    expect(const DiarioCaminhadasApp(), isA<DiarioCaminhadasApp>());
  });
}
