class PromptPayQrPayload {
  static const _aid = 'A000000677010111';

  static String build({
    required String target,
    required double amount,
  }) {
    if (amount <= 0) {
      throw ArgumentError('ยอด PromptPay ต้องมากกว่า 0');
    }

    final digits = target.replaceAll(RegExp(r'\D'), '');
    final merchantAccount = _merchantAccount(digits);
    final amountText = amount.toStringAsFixed(2);

    final payload = StringBuffer()
      ..write(_tlv('00', '01'))
      ..write(_tlv('01', '12'))
      ..write(_tlv('29', merchantAccount))
      ..write(_tlv('53', '764'))
      ..write(_tlv('54', amountText))
      ..write(_tlv('58', 'TH'))
      ..write('6304');

    final crc = _crc16(payload.toString()).toRadixString(16).toUpperCase();
    return '${payload.toString()}${crc.padLeft(4, '0')}';
  }

  static String _merchantAccount(String digits) {
    if (digits.length == 10 && digits.startsWith('0')) {
      return '${_tlv('00', _aid)}${_tlv('01', '0066${digits.substring(1)}')}';
    }
    if (digits.length == 13) {
      return '${_tlv('00', _aid)}${_tlv('02', digits)}';
    }
    if (digits.length == 15) {
      return '${_tlv('00', _aid)}${_tlv('03', digits)}';
    }
    throw ArgumentError(
      'PromptPay ต้องเป็นเบอร์ 10 หลัก, เลขบัตร 13 หลัก หรือ e-Wallet 15 หลัก',
    );
  }

  static String _tlv(String tag, String value) {
    final length = value.length.toString().padLeft(2, '0');
    return '$tag$length$value';
  }

  static int _crc16(String input) {
    var crc = 0xFFFF;
    for (final unit in input.codeUnits) {
      crc ^= unit << 8;
      for (var i = 0; i < 8; i++) {
        if ((crc & 0x8000) != 0) {
          crc = (crc << 1) ^ 0x1021;
        } else {
          crc <<= 1;
        }
        crc &= 0xFFFF;
      }
    }
    return crc;
  }
}
