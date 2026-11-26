import 'dart:io';

import 'failure.dart';

/// Converte erros internos em mensagens seguras para a interface.
///
/// Detalhes técnicos continuam disponíveis no objeto original para logs, mas
/// SQLite, stack traces, caminhos e a palavra `null` não chegam ao usuário.
String userErrorMessage(Object error, {String? fallback}) {
  if (error is Failure) return error.message;
  if (error is FormatException) {
    final message = error.message.toString().trim();
    return message.isEmpty
        ? (fallback ?? 'Os dados informados são inválidos.')
        : message;
  }
  if (error is FileSystemException) {
    return fallback ??
        'Não foi possível acessar o arquivo. Verifique a permissão e tente novamente.';
  }
  return sanitizeUserErrorMessage(error.toString(), fallback: fallback);
}

String sanitizeUserErrorMessage(String raw, {String? fallback}) {
  var message = raw.trim();
  for (final prefix in const [
    'Exception: ',
    'FormatException: ',
    'Failure: ',
    'ValidationFailure: ',
    'DatabaseFailure: ',
  ]) {
    if (message.startsWith(prefix)) {
      message = message.substring(prefix.length).trim();
    }
  }

  final technical = RegExp(
    r'(sqlite|databaseexception|stack trace|null check operator|no such table|foreign key constraint|package:|\.dart:\d+|file system exception)',
    caseSensitive: false,
  );
  if (message.isEmpty ||
      message.toLowerCase() == 'null' ||
      technical.hasMatch(message)) {
    return fallback ?? 'Não foi possível concluir a operação. Tente novamente.';
  }
  return message;
}
