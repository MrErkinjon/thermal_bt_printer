import 'dart:typed_data';
import 'dart:convert';
import '../../domain/generator_interface.dart';

class EscPosGenerator implements IPrinterGenerator {
  final List<int> _buffer = [];

  @override
  Uint8List get bytes => Uint8List.fromList(_buffer);

  @override
  void reset() {
    _buffer.clear();
    // Initialize printer: ESC @
    _buffer.addAll([0x1B, 0x40]);
  }

  @override
  void text(
    String text, {
    bool bold = false,
    bool underline = false,
    PrinterAlign align = PrinterAlign.left,
    PrinterSize size = PrinterSize.normal,
  }) {
    // 1. Align: ESC a n
    // 0: Left, 1: Center, 2: Right
    int alignByte = 0;
    if (align == PrinterAlign.center) alignByte = 1;
    if (align == PrinterAlign.right) alignByte = 2;
    _buffer.addAll([0x1B, 0x61, alignByte]);

    // 2. Bold: ESC E n
    _buffer.addAll([0x1B, 0x45, bold ? 1 : 0]);

    // 3. Underline: ESC - n
    _buffer.addAll([0x1B, 0x2D, underline ? 1 : 0]);

    // 4. Size: GS ! n
    // n = (width_msg << 4) | height_msg
    // 0x00 = Normal, 0x11 = Double Height & Width
    int sizeByte = 0x00;
    if (size == PrinterSize.medium) sizeByte = 0x00; // Normal for now
    if (size == PrinterSize.large) sizeByte = 0x11;
    if (size == PrinterSize.extraLarge) {
      sizeByte = 0x22; // Just an example mapping
    }
    _buffer.addAll([0x1D, 0x21, sizeByte]);

    // 5. Text content (defaulting to CP437 or similar if not specified often requires encoding handling)
    // For now using utf8 but printers need specific Codepages usually.
    // TODO: Implement Codepage handling.
    // Ideally we convert text to bytes using a specific encoding.
    // Simple ASCII/UTF8 mostly for testing.
    List<int> textBytes = utf8.encode(text);
    _buffer.addAll(textBytes);

    // Add newline implicitly? Or let user handle it?
    // Usually 'text' blocks don't imply newline unless specified.
    // But for convenience many commands add LF.
    // Let's NOT add LF here to allow composing lines.
  }

  @override
  void feed(int lines) {
    // ESC d n
    _buffer.addAll([0x1B, 0x64, lines]);
  }

  @override
  void cut({bool full = false}) {
    // GS V m
    // 65: Full cut, 66: Partial cut
    _buffer.addAll([0x1D, 0x56, full ? 65 : 66, 0]);
  }

  @override
  void beep() {
    // ESC B n t
    _buffer.addAll([0x1B, 0x42, 3, 2]); // Beep 3 times, 200ms
  }
}
