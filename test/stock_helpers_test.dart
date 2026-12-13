import 'package:test/test.dart';
import 'package:umkm_platform_api/utils/stock_helpers.dart';

void main() {
  group('parsePositiveQuantity', () {
    test('menerima integer positif dan string angka positif', () {
      expect(parsePositiveQuantity(3), 3);
      expect(parsePositiveQuantity('4'), 4);
    });

    test('menolak nol, angka negatif, desimal, dan nilai kosong', () {
      expect(parsePositiveQuantity(0), isNull);
      expect(parsePositiveQuantity(-1), isNull);
      expect(parsePositiveQuantity('1.5'), isNull);
      expect(parsePositiveQuantity(null), isNull);
    });
  });
}
