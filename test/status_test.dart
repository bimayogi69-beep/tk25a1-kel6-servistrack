
import 'package:flutter_test/flutter_test.dart';
import 'package:servistrack/widgets/service_status.dart';

void main() {
  test('status hanya boleh maju satu tahap', () {
    expect(isNextStatus('diterima', 'dikerjakan'), isTrue);
    expect(isNextStatus('dikerjakan', 'selesai'), isTrue);
    expect(isNextStatus('selesai', 'diambil'), isTrue);
  });

  test('status tidak boleh melompati tahapan atau mundur', () {
    expect(isNextStatus('diterima', 'selesai'), isFalse);
    expect(isNextStatus('dikerjakan', 'diambil'), isFalse);
    expect(isNextStatus('diambil', 'diterima'), isFalse);
  });
}
