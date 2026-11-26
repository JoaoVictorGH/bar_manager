import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/utils/pix_payload.dart';

void main() {
  test('gera BR Code Pix com telefone, valor e CRC vÃ¡lidos', () {
    final payload = PixPayload.gerar(
      telefone: '(11) 99999-9999',
      nomeRecebedor: 'Gestor Cezinha',
      cidade: 'SÃ£o Paulo',
      valor: 42.5,
    );

    expect(payload, startsWith('000201'));
    expect(payload, contains('0014br.gov.bcb.pix'));
    expect(payload, contains('0114+5511999999999'));
    expect(payload, contains('540542.50'));
    expect(payload, contains('6009SAO PAULO'));
    expect(payload, matches(RegExp(r'6304[0-9A-F]{4}$')));
  });

  test('rejeita telefone ou valor invÃ¡lido', () {
    expect(
      () => PixPayload.gerar(
        telefone: '123',
        nomeRecebedor: 'Gestor Cezinha',
        cidade: 'SÃ£o Paulo',
        valor: 10,
      ),
      throwsFormatException,
    );
    expect(
      () => PixPayload.gerar(
        telefone: '11999999999',
        nomeRecebedor: 'Gestor Cezinha',
        cidade: 'SÃ£o Paulo',
        valor: 0,
      ),
      throwsFormatException,
    );
  });
}

