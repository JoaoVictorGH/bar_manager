import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/shared/widgets/components/premium_text_field.dart';

void main() {
  testWidgets('campo numerico limpa zero ao receber foco', (tester) async {
    final controller = TextEditingController(text: '0,00');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PremiumTextField(
            label: 'Valor',
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextFormField));
    await tester.pump();

    expect(controller.text, isEmpty);
  });

  testWidgets('campo numerico seleciona valor existente ao receber foco', (
    tester,
  ) async {
    final controller = TextEditingController(text: '12,50');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PremiumTextField(
            label: 'Valor',
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextFormField));
    await tester.pump();

    expect(
      controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 5),
    );
  });
}

