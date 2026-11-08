import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// USB HID barcode capture for the sales page.
///
/// - Active only while this route is current (sales page, no covering route).
/// - If an editable field is focused: do not intercept — the scanner types into
///   that field.
/// - If nothing editable is focused: buffer the scan and call [onScan] (add to
///   cart).
class BarcodeKeyCapture extends StatefulWidget {
  const BarcodeKeyCapture({
    super.key,
    required this.onScan,
    required this.child,
  });

  final ValueChanged<String> onScan;
  final Widget child;

  @override
  State<BarcodeKeyCapture> createState() => _BarcodeKeyCaptureState();
}

class _BarcodeKeyCaptureState extends State<BarcodeKeyCapture> {
  final _buffer = StringBuffer();
  Timer? _reset;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _reset?.cancel();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) {
      return false;
    }
    // (1) Sales page only — ignore when a dialog / other route is on top.
    if (ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    if (HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isAltPressed) {
      return false;
    }
    // (4) Focused TextField / EditableText → let HID keys land there.
    if (_editableFocused()) {
      _clearBuffer();
      return false;
    }

    // (2)+(3) No field focus → capture scan, then [onScan] adds to cart.
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.tab) {
      final hasCode = _buffer.toString().trim().isNotEmpty;
      _submitBuffer();
      return hasCode;
    }

    final char = _scanCharacter(event);
    if (char == null) {
      return false;
    }

    _buffer.write(char);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 700), _submitIfBarcode);
    return true;
  }

  void _clearBuffer() {
    _buffer.clear();
    _reset?.cancel();
  }

  void _submitBuffer() {
    final code = _buffer.toString().trim();
    _clearBuffer();
    if (code.isEmpty) {
      return;
    }
    widget.onScan(code);
  }

  void _submitIfBarcode() {
    final code = _buffer.toString().trim();
    _buffer.clear();
    if (code.length < 4) {
      return;
    }
    widget.onScan(code);
  }

  String? _scanCharacter(KeyEvent event) {
    final raw = event.character;
    if (raw != null &&
        raw.isNotEmpty &&
        raw != '\n' &&
        raw != '\r' &&
        raw != '\t') {
      return raw;
    }

    final label = event.logicalKey.keyLabel;
    if (label.length != 1) {
      return null;
    }
    return label;
  }

  bool _editableFocused() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) {
      return false;
    }

    var editable = false;
    focus.context?.visitAncestorElements((element) {
      if (element.widget is EditableText) {
        editable = true;
        return false;
      }
      return true;
    });
    return editable;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
