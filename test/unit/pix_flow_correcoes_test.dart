import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/core/utils/pix_payload.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';

void main() {
  group('CorreÃ§Ã£o 1 â€” Tratamento de erros PIX', () {
    test('lanÃ§a FormatException quando telefone Ã© muito curto', () {
      expect(
        () => PixPayload.gerar(
          telefone: '123',
          nomeRecebedor: 'Gestor Cezinha',
          cidade: 'SÃ£o Paulo',
          valor: 10.0,
        ),
        throwsFormatException,
      );
    });

    test('lanÃ§a FormatException quando valor Ã© zero', () {
      expect(
        () => PixPayload.gerar(
          telefone: '(11) 99999-9999',
          nomeRecebedor: 'Gestor Cezinha',
          cidade: 'SÃ£o Paulo',
          valor: 0,
        ),
        throwsFormatException,
      );
    });

    test('lanÃ§a FormatException quando valor Ã© negativo', () {
      expect(
        () => PixPayload.gerar(
          telefone: '(11) 99999-9999',
          nomeRecebedor: 'Gestor Cezinha',
          cidade: 'SÃ£o Paulo',
          valor: -5.0,
        ),
        throwsFormatException,
      );
    });

    test('userErrorMessage converte FormatException em mensagem legÃ­vel', () {
      final erro = FormatException('Telefone Pix invÃ¡lido.');
      final mensagem = userErrorMessage(erro);
      expect(mensagem, 'Telefone Pix invÃ¡lido.');
    });

    test('userErrorMessage usa fallback quando mensagem estÃ¡ vazia', () {
      final erro = FormatException('');
      final mensagem = userErrorMessage(
        erro,
        fallback: 'NÃ£o foi possÃ­vel gerar o QR Code Pix.',
      );
      expect(mensagem, 'NÃ£o foi possÃ­vel gerar o QR Code Pix.');
    });

    test('gera payload vÃ¡lido para telefone com DDD e mÃ¡scara', () {
      final payload = PixPayload.gerar(
        telefone: '(11) 99999-9999',
        nomeRecebedor: 'Gestor Cezinha',
        cidade: 'SÃ£o Paulo',
        valor: 42.5,
      );
      expect(payload, startsWith('000201'));
      expect(payload, contains('540542.50'));
      expect(payload, matches(RegExp(r'6304[0-9A-F]{4}$')));
    });
  });

  group('CorreÃ§Ã£o 2 â€” FinalizaÃ§Ã£o bem-sucedida e proteÃ§Ã£o contra duplo toque', () {
    test('PixPayload gerado com sucesso nÃ£o lanÃ§a exceÃ§Ã£o', () {
      expect(
        () => PixPayload.gerar(
          telefone: '11999999999',
          nomeRecebedor: 'Gestor Cezinha',
          cidade: 'SÃ£o Paulo',
          valor: 100.0,
          txid: 'PED123',
        ),
        returnsNormally,
      );
    });

    test('payload contÃ©m txid normalizado', () {
      final payload = PixPayload.gerar(
        telefone: '(11) 99999-9999',
        nomeRecebedor: 'Gestor Cezinha',
        cidade: 'SÃ£o Paulo',
        valor: 10.0,
        txid: 'PED123',
      );
      expect(payload, contains('0506PED123'));
    });
  });
}

