import 'package:flutter_test/flutter_test.dart';
import 'package:thermal_bt_printer/src/infrastructure/protocol/esc_pos_generator.dart';

void main() {
  group('EscPosGenerator', () {
    late EscPosGenerator generator;

    setUp(() {
      generator = EscPosGenerator();
      generator.reset();
    });

    test('initialization adds reset command', () {
      // Reset is called in setUp.
      // Expect ESC @ (27, 64)
      expect(generator.bytes, equals([0x1B, 0x40]));
    });

    test('feed adds correct bytes', () {
      generator.feed(3);
      // init (2) + ESC d 3
      expect(generator.bytes.sublist(2), equals([0x1B, 0x64, 3]));
    });

    test('text with bold adds bold command', () {
      generator.text('A', bold: true);
      // init (2)
      // Align default (ESC a 0) -> 27, 97, 0
      // Bold on (ESC E 1) -> 27, 69, 1
      // Underline off (ESC - 0) -> 27, 45, 0
      // Size normal (GS ! 0) -> 29, 33, 0
      // 'A' -> 65

      final bytes = generator.bytes.sublist(2);
      // Verify contains Bold ON
      expect(bytes, containsAllInOrder([0x1B, 0x45, 1]));
    });

    test('cut adds cut command', () {
      generator.cut(full: true);
      // GS V 65 0
      expect(generator.bytes.sublist(2), equals([0x1D, 0x56, 65, 0]));
    });
  });
}
