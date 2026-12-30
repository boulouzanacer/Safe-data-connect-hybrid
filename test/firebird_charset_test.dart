import 'package:flutter_test/flutter_test.dart';
import 'package:safe_data_connect_flutter/data/firebird/firebird_charset.dart';

void main() {
  test('Win1256 decode les octets arabes (Windows-1256)', () {
    // 'متحرك' encode en Windows-1256 : MEEM, TEH, HAH, REH, KAF.
    final bytes = <int>[0xE3, 0xCA, 0xCD, 0xD1, 0xDF];
    expect(Win1256.decode(bytes), 'متحرك');
  });

  test('Win1256 aller-retour encode/decode', () {
    const text = 'قلم حبر 12345';
    expect(Win1256.decode(Win1256.encode(text)), text);
  });

  test('les octets ASCII sont preserves', () {
    expect(Win1256.decode(<int>[0x41, 0x42, 0x43]), 'ABC');
    expect(Win1256.encode('ABC'), <int>[0x41, 0x42, 0x43]);
  });

  test('Win1256Codec est un Encoding coherent', () {
    const codec = Win1256Codec();
    expect(codec.name, 'windows-1256');
    expect(codec.encode('متحرك'), <int>[0xE3, 0xCA, 0xCD, 0xD1, 0xDF]);
    expect(codec.decode(<int>[0xE3, 0xCA, 0xCD, 0xD1, 0xDF]), 'متحرك');
  });
}
