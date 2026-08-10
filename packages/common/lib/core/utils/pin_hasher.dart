import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class PinHasher {
  static String hash(String pin) =>
      sha256.convert(utf8.encode(pin.trim())).toString();
}
