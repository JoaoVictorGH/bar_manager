import 'package:flutter_test/flutter_test.dart';
import 'package:bar_manager/shared/services/failure.dart';
import 'package:bar_manager/shared/services/user_error_message.dart';

void main() {
  test('preserva mensagem humana de validação', () {
    expect(
      userErrorMessage(const ValidationFailure('Selecione uma categoria.')),
      'Selecione uma categoria.',
    );
  });

  test('remove prefixo técnico de exceção simples', () {
    expect(
      sanitizeUserErrorMessage('Exception: Informe um valor válido.'),
      'Informe um valor válido.',
    );
  });

  test('oculta detalhes de SQLite e null', () {
    expect(
      sanitizeUserErrorMessage('SqliteException: no such table: produtos'),
      'Não foi possível concluir a operação. Tente novamente.',
    );
    expect(
      sanitizeUserErrorMessage('null'),
      'Não foi possível concluir a operação. Tente novamente.',
    );
  });
}
