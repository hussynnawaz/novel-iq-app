import 'package:flutter_test/flutter_test.dart';
import 'package:noveliq/src/core/theme/app_colors.dart';

void main() {
  test('Brand palette is defined', () {
    expect(AppColors.primary.value, 0xFF00B8D9);
    expect(AppColors.bgDark.value, 0xFF0B1020);
  });
}
