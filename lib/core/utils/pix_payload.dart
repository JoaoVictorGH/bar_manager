class PixPayload {
  PixPayload._();

  static String gerar({
    required String telefone,
    required String nomeRecebedor,
    required String cidade,
    required double valor,
    String txid = '***',
  }) {
    var chave = telefone.replaceAll(RegExp(r'\D'), '');
    if (chave.startsWith('55') && chave.length >= 12) {
      chave = chave.substring(2);
    }
    if (chave.length != 10 && chave.length != 11) {
      throw const FormatException('Telefone Pix inválido.');
    }
    if (!valor.isFinite || valor <= 0 || valor > 9999999999.99) {
      throw const FormatException('Valor Pix inválido.');
    }

    final nome = _normalizar(nomeRecebedor, 25, fallback: 'GESTOR CEZINHA');
    final cidadeNormalizada = _normalizar(cidade, 15, fallback: 'SAO PAULO');
    final txidNormalizado = _normalizar(txid, 25, fallback: '***');
    final contaPix = _campo('00', 'br.gov.bcb.pix') + _campo('01', '+55$chave');
    final dadosAdicionais = _campo('05', txidNormalizado);
    final semCrc =
        (StringBuffer()
              ..write(_campo('00', '01'))
              ..write(_campo('26', contaPix))
              ..write(_campo('52', '0000'))
              ..write(_campo('53', '986'))
              ..write(_campo('54', valor.toStringAsFixed(2)))
              ..write(_campo('58', 'BR'))
              ..write(_campo('59', nome))
              ..write(_campo('60', cidadeNormalizada))
              ..write(_campo('62', dadosAdicionais))
              ..write('6304'))
            .toString();
    return '$semCrc${_crc16Ccitt(semCrc)}';
  }

  static String _campo(String id, String valor) {
    if (valor.length > 99) {
      throw const FormatException('Campo Pix excede o tamanho permitido.');
    }
    return '$id${valor.length.toString().padLeft(2, '0')}$valor';
  }

  static String _normalizar(
    String valor,
    int limite, {
    required String fallback,
  }) {
    const origem = 'ÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const destino = 'AAAAAEEEEIIIIOOOOOUUUUC';
    var resultado = valor.trim().toUpperCase();
    for (var i = 0; i < origem.length; i++) {
      resultado = resultado.replaceAll(origem[i], destino[i]);
    }
    resultado = resultado.replaceAll(RegExp(r'[^A-Z0-9 *]'), '');
    if (resultado.isEmpty) resultado = fallback;
    return resultado.length <= limite
        ? resultado
        : resultado.substring(0, limite);
  }

  static String _crc16Ccitt(String payload) {
    var crc = 0xFFFF;
    for (final byte in payload.codeUnits) {
      crc ^= byte << 8;
      for (var bit = 0; bit < 8; bit++) {
        crc =
            (crc & 0x8000) != 0
                ? ((crc << 1) ^ 0x1021) & 0xFFFF
                : (crc << 1) & 0xFFFF;
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
