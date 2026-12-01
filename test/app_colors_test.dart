import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:puzzlora/app/theme/app_colors.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('La palette respecte les codes officiels du GDD', () {
    expect(AppColors.backgroundPrimary, const Color(0xFF11182B));
    expect(AppColors.backgroundSecondary, const Color(0xFF202B45));
    expect(AppColors.primary, const Color(0xFF7957F5));
    expect(AppColors.secondary, const Color(0xFF40C8E8));
    expect(AppColors.accent, const Color(0xFFFF856F));
    expect(AppColors.reward, const Color(0xFFFFC857));
    expect(AppColors.textPrimary, const Color(0xFFF7F8FC));
    expect(AppColors.textSecondary, const Color(0xFFA9B4CB));
    expect(AppColors.success, const Color(0xFF62D6A2));
    expect(AppColors.error, const Color(0xFFFF6B78));
  });

  test('Les textes sont lisibles sur les fonds (contraste >= 4,5)', () {
    expect(
      _contrast(AppColors.textPrimary, AppColors.backgroundPrimary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textSecondary, AppColors.backgroundPrimary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textSecondary, AppColors.backgroundSecondary),
      greaterThanOrEqualTo(4.5),
    );
  });
}
