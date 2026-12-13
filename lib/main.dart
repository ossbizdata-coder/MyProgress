import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

void main() => runApp(const MyProgressApp());

typedef SubjectVisual = (String, Color, Color);

class SafeAssetImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? fallback;

  const SafeAssetImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return fallback ?? Icon(Icons.image_not_supported_rounded, size: width ?? height ?? 24, color: const Color(0xFF9CA3AF));
      },
    );
  }
}

String? subjectAssetPath(String subject) {
  final name = subject.toLowerCase();
  if (name.contains('math')) return 'assets/icons/mathematics.png';
  if (name.contains('science') || name.contains('sci') || name.contains('scei')) return 'assets/icons/science.png';
  if (name.contains('buddh')) return 'assets/icons/buddhism.png';
  if (name.contains('art')) return 'assets/icons/art.png';
  if (name.contains('dance')) return 'assets/icons/dance.png';
  if (name.contains('music')) return 'assets/icons/music.png';
  if (name.contains('computer') || name.contains('ict') || name.contains('it')) return 'assets/icons/ict.png';
  if (name.contains('english')) return 'assets/icons/english.png';
  if (name.contains('sinhala')) return 'assets/icons/sinhala.png';
  if (name.contains('tamil')) return 'assets/icons/tamil.png';
  if (name.contains('history')) return 'assets/icons/history.png';
  if (name.contains('geo')) return 'assets/icons/geography.png';
  if (name.contains('swim')) return 'assets/icons/swimming.png';
  if (name.contains('speech')) return 'assets/icons/speech.png';
  if (name.contains('drama')) return 'assets/icons/drama.png';
  if (name.contains('sport') || name.contains('pe')) return 'assets/icons/sports.png';
  return null;
}

class SubjectAssetIcon extends StatelessWidget {
  final String subject;
  final double size;

  const SubjectAssetIcon({super.key, required this.subject, required this.size});

  @override
  Widget build(BuildContext context) {
    final assetPath = subjectAssetPath(subject);
    if (assetPath != null) {
      return SafeAssetImage(assetPath: assetPath, width: size, height: size, fit: BoxFit.contain);
    }

    final style = subjectStyle(subject, {});
    return Text(style.$1, style: TextStyle(fontSize: size * 0.72));
  }
}

class AppThemePalette {
  final Color seedColor;
  final Color scaffoldBackground;
  final Color cardShadow;
  final Color navIndicator;
  final Color navSelectedText;
  final Color dashboardBannerStart;
  final Color dashboardBannerEnd;
  final Color dashboardTopBackground;
  final Color dashboardBottomBackground;

  const AppThemePalette({
    required this.seedColor,
    required this.scaffoldBackground,
    required this.cardShadow,
    required this.navIndicator,
    required this.navSelectedText,
    required this.dashboardBannerStart,
    required this.dashboardBannerEnd,
    required this.dashboardTopBackground,
    required this.dashboardBottomBackground,
  });
}

String normalizeGender(String value) => value.toLowerCase() == 'female' ? 'female' : 'male';

// Themes are personal preferences, not gender-based. Keep legacy theme IDs
// so existing locally saved profiles continue to load without migration.
const List<String> _allChildThemes = [
  'blue', 'purple', 'pink', 'lightGreen', 'yellow', 'coral', 'brown', 'black',
];

List<String> themeOptionsForGender(String gender) => _allChildThemes;

String defaultThemeForGender(String gender) {
  return normalizeGender(gender) == 'female' ? 'pink' : 'blue';
}

String normalizeThemeForGender(String gender, String theme) {
  return _allChildThemes.contains(theme) ? theme : defaultThemeForGender(gender);
}

String themeLabel(String theme) {
  switch (theme) {
    case 'lightGreen':
      return 'Light Green';
    case 'pink':
      return 'Pink';
    case 'purple':
      return 'Purple';
    case 'blue':
      return 'Blue';
    case 'brown':
      return 'Brown';
    case 'black':
      return 'Black';
    case 'yellow':
      return 'Sunny Yellow';
    case 'coral':
      return 'Coral';
    default:
      return theme;
  }
}

AppThemePalette paletteForProfile(String gender, String theme) {
  final normalizedTheme = normalizeThemeForGender(gender, theme);
  switch (normalizedTheme) {
    case 'pink':
      return const AppThemePalette(
        seedColor: Color(0xFFE94FAD), scaffoldBackground: Color(0xFFFFF4FA),
        cardShadow: Color(0x22E94FAD), navIndicator: Color(0xFFFFD8EF),
        navSelectedText: Color(0xFFB92F83), dashboardBannerStart: Color(0xFFE94FAD),
        dashboardBannerEnd: Color(0xFFFF86C8), dashboardTopBackground: Color(0xFFFFEAF6),
        dashboardBottomBackground: Color(0xFFFFF7FB),
      );
    case 'purple':
      return const AppThemePalette(
        seedColor: Color(0xFF8657E8), scaffoldBackground: Color(0xFFF7F3FF),
        cardShadow: Color(0x228657E8), navIndicator: Color(0xFFE8DCFF),
        navSelectedText: Color(0xFF6338C4), dashboardBannerStart: Color(0xFF8657E8),
        dashboardBannerEnd: Color(0xFFB08BFF), dashboardTopBackground: Color(0xFFF0E9FF),
        dashboardBottomBackground: Color(0xFFFAF7FF),
      );
    case 'lightGreen':
      return const AppThemePalette(
        seedColor: Color(0xFF24B978), scaffoldBackground: Color(0xFFF1FCF6),
        cardShadow: Color(0x2224B978), navIndicator: Color(0xFFD4F6E4),
        navSelectedText: Color(0xFF168653), dashboardBannerStart: Color(0xFF20B879),
        dashboardBannerEnd: Color(0xFF69D99D), dashboardTopBackground: Color(0xFFE6FAEF),
        dashboardBottomBackground: Color(0xFFF6FFF9),
      );
    case 'yellow':
      return const AppThemePalette(
        seedColor: Color(0xFFF2AE20), scaffoldBackground: Color(0xFFFFFBEE),
        cardShadow: Color(0x22F2AE20), navIndicator: Color(0xFFFFE9A8),
        navSelectedText: Color(0xFF9B6900), dashboardBannerStart: Color(0xFFF5B82E),
        dashboardBannerEnd: Color(0xFFFFD76B), dashboardTopBackground: Color(0xFFFFF5D8),
        dashboardBottomBackground: Color(0xFFFFFCF2),
      );
    case 'coral':
      return const AppThemePalette(
        seedColor: Color(0xFFFF7568), scaffoldBackground: Color(0xFFFFF5F2),
        cardShadow: Color(0x22FF7568), navIndicator: Color(0xFFFFDDD7),
        navSelectedText: Color(0xFFC64A40), dashboardBannerStart: Color(0xFFFF7568),
        dashboardBannerEnd: Color(0xFFFFA18D), dashboardTopBackground: Color(0xFFFFECE7),
        dashboardBottomBackground: Color(0xFFFFF8F5),
      );
    case 'brown':
      return const AppThemePalette(
        seedColor: Color(0xFFB8753D), scaffoldBackground: Color(0xFFFFF8F1),
        cardShadow: Color(0x22B8753D), navIndicator: Color(0xFFF8E3CE),
        navSelectedText: Color(0xFF8A4D22), dashboardBannerStart: Color(0xFFB8753D),
        dashboardBannerEnd: Color(0xFFE2A66B), dashboardTopBackground: Color(0xFFFFF0E0),
        dashboardBottomBackground: Color(0xFFFFFAF4),
      );
    case 'black':
      return const AppThemePalette(
        seedColor: Color(0xFF526477), scaffoldBackground: Color(0xFFF3F7FA),
        cardShadow: Color(0x22526477), navIndicator: Color(0xFFDCE7F0),
        navSelectedText: Color(0xFF34495E), dashboardBannerStart: Color(0xFF526477),
        dashboardBannerEnd: Color(0xFF8298AE), dashboardTopBackground: Color(0xFFEAF1F7),
        dashboardBottomBackground: Color(0xFFF7FAFC),
      );
    case 'blue':
    default:
      return const AppThemePalette(
        seedColor: Color(0xFF258FEA), scaffoldBackground: Color(0xFFF1F8FF),
        cardShadow: Color(0x22258FEA), navIndicator: Color(0xFFD9EEFF),
        navSelectedText: Color(0xFF176BB5), dashboardBannerStart: Color(0xFF258FEA),
        dashboardBannerEnd: Color(0xFF65C6F5), dashboardTopBackground: Color(0xFFE6F5FF),
        dashboardBottomBackground: Color(0xFFF7FCFF),
      );
  }
}

const Map<String, double> _gradeScale = {
  'A+': 98,
  'A': 92,
  'A-': 86,
  'B+': 80,
  'B': 74,
  'B-': 68,
  'C+': 62,
  'C': 56,
  'C-': 50,
  'D+': 45,
  'D': 40,
  'D-': 35,
  'E': 30,
  'S': 52,
};

const List<String> _gradeBarScale = ['C-', 'C', 'C+', 'B-', 'B', 'B+', 'A-', 'A', 'A+'];

Map<String, dynamic>? parseScoreInput(String input) {
  final cleaned = input.trim().toUpperCase().replaceAll(' ', '');
  if (cleaned.isEmpty) return null;

  final numeric = double.tryParse(cleaned);
  if (numeric != null && numeric >= 0 && numeric <= 100) {
    return {'mark': numeric, 'grade': null};
  }

  final mapped = _gradeScale[cleaned];
  if (mapped != null) {
    return {'mark': mapped, 'grade': cleaned};
  }

  return null;
}

String formatScore(Map<String, dynamic> result) {
  final grade = result['grade']?.toString().trim() ?? '';
  if (grade.isNotEmpty) return grade;
  final mark = ((result['mark'] as num?) ?? 0).toDouble();
  return '${mark.toStringAsFixed(mark % 1 == 0 ? 0 : 1)}%';
}

double scoreProgressPercent(Map<String, dynamic> result) {
  final grade = result['grade']?.toString().trim().toUpperCase() ?? '';
  if (grade.isNotEmpty) {
    final index = _gradeBarScale.indexOf(grade);
    if (index >= 0) {
      return (index / (_gradeBarScale.length - 1)) * 100;
    }
    final mapped = _gradeScale[grade];
    if (mapped != null) return mapped;
  }
  final mark = ((result['mark'] as num?) ?? 0).toDouble();
  return mark.clamp(0, 100);
}

String greetingByTime() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String overallPerformanceMessage(double average) {
  if (average >= 81) return 'Superstar! Fantastic work!';
  if (average >= 61) return "You're doing amazing!";
  if (average >= 31) return 'Great effort! Keep going!';
  return 'Keep trying! You can do it!';
}

Color overallPerformanceColor(double average) {
  if (average >= 85) return const Color(0xFF18B35B);
  if (average >= 70) return const Color(0xFF2E86FF);
  if (average >= 55) return const Color(0xFFFF9E2C);
  return const Color(0xFFE45A5A);
}

class AppDesignTokens {
  static const double cardRadius = 24;
  static const double cardRadiusSmall = 22;
  static const double buttonRadius = 16;
  static const double inputRadius = 16;
  static const Color accentSkyBlue = Color(0xFF42B9F5);
  static const Color accentPurple = Color(0xFF9665E9);
  static const Color accentPink = Color(0xFFF45BAA);
  static const Color accentGreen = Color(0xFF43C985);
  static const Color accentYellow = Color(0xFFFFC83D);
  static const Color accentCoral = Color(0xFFFF796D);
}

class AnimatedProgressPill extends StatelessWidget {
  final double value;
  final Color color;
  final Color backgroundColor;
  final double minHeight;

  const AnimatedProgressPill({
    super.key,
    required this.value,
    required this.color,
    required this.backgroundColor,
    this.minHeight = 12,
  });

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0, 1).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return LinearProgressIndicator(
            minHeight: minHeight,
            value: animatedValue,
            backgroundColor: backgroundColor,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          );
        },
      ),
    );
  }
}

class AnimatedProgressRing extends StatelessWidget {
  final double percent;
  final Color color;
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final TextStyle textStyle;

  const AnimatedProgressRing({
    super.key,
    required this.percent,
    required this.color,
    required this.trackColor,
    required this.textStyle,
    this.size = 122,
    this.strokeWidth = 13,
  });

  @override
  Widget build(BuildContext context) {
    final target = (percent.clamp(0, 100)) / 100;
    final innerDiameter = (size - (strokeWidth * 2) - 6).clamp(0, size).toDouble();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: target.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return CircularProgressIndicator(
                value: animatedValue,
                strokeWidth: strokeWidth,
                backgroundColor: trackColor,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              );
            },
          ),
          Container(
            width: innerDiameter,
            height: innerDiameter,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SizedBox(
              width: innerDiameter * 0.86,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('${percent.toStringAsFixed(0)}%', style: textStyle, maxLines: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FriendlyNavIcon extends StatelessWidget {
  final Color color;
  final bool selected;
  final String assetPath;

  const _FriendlyNavIcon({
    required this.color,
    this.selected = false,
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.16) : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SafeAssetImage(assetPath: assetPath, fit: BoxFit.contain),
      ),
    );
  }
}

SubjectVisual _baseSubjectStyle(String subject) {
  final name = subject.toLowerCase();
  if (name.contains('math')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂÃƒâ€šÃ‚Â¢', const Color(0xFF6658D3), const Color(0xFFF1EEFF));
  if (name.contains('science') || name.contains('sci') || name.contains('scei')) {
    return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚Â§Ãƒâ€šÃ‚Âª', const Color(0xFF26A69A), const Color(0xFFE7F7F4));
  }
  if (name.contains('buddh')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚ÂªÃƒâ€šÃ‚Â·', const Color(0xFFB0468F), const Color(0xFFFFE6F4));
  if (name.contains('art')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â½Ãƒâ€šÃ‚Â¨', const Color(0xFFFF8A65), const Color(0xFFFFF0EC));
  if (name.contains('dance')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢Ãƒâ€ Ã¢â‚¬â„¢', const Color(0xFFE35A8D), const Color(0xFFFFEDF5));
  if (name.contains('music')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â½Ãƒâ€šÃ‚Âµ', const Color(0xFF4F86F7), const Color(0xFFEAF2FF));
  if (name.contains('computer') || name.contains('ict') || name.contains('it')) {
    return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢Ãƒâ€šÃ‚Â»', const Color(0xFF0097A7), const Color(0xFFE5F9FC));
  }
  if (name.contains('english')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂÃƒâ€šÃ‚Â¤', const Color(0xFF7E57C2), const Color(0xFFF0EAFE));
  if (name.contains('sinhala')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒâ€šÃ‚Â', const Color(0xFF5E35B1), const Color(0xFFEEE8FF));
  if (name.contains('tamil')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“', const Color(0xFF6D4C41), const Color(0xFFF3ECE9));
  if (name.contains('history')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚ÂÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂºÃƒÆ’Ã‚Â¯Ãƒâ€šÃ‚Â¸Ãƒâ€šÃ‚Â', const Color(0xFF8D6E63), const Color(0xFFF6EFEA));
  if (name.contains('geo')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã¢â‚¬â„¢Ãƒâ€šÃ‚Â', const Color(0xFF2E7D32), const Color(0xFFEAF7EC));
  if (name.contains('swim')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚ÂÃƒâ€¦Ã‚Â ', const Color(0xFF0288D1), const Color(0xFFE8F6FF));
  if (name.contains('speech')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â½Ãƒâ€šÃ‚Â¤', const Color(0xFF8E24AA), const Color(0xFFF7E9FF));
  if (name.contains('drama')) return ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â½Ãƒâ€šÃ‚Â­', const Color(0xFF5E35B1), const Color(0xFFEEE8FF));
  if (name.contains('sport') || name.contains('pe')) return ('ÃƒÆ’Ã‚Â¢Ãƒâ€¦Ã‚Â¡Ãƒâ€šÃ‚Â½', const Color(0xFFEF6C00), const Color(0xFFFFF1E2));

  final fallback = <(String, Color, Color)>[
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒâ€¹Ã…â€œ', const Color(0xFF5B43C8), const Color(0xFFEDE9FF)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â', const Color(0xFF2E7D32), const Color(0xFFEAF7EC)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢', const Color(0xFFEF6C00), const Color(0xFFFFF1E2)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢', const Color(0xFFD84315), const Color(0xFFFFECE6)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚Â§Ãƒâ€šÃ‚Â ', const Color(0xFF7E57C2), const Color(0xFFF0EAFE)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂºÃƒâ€šÃ‚Â°ÃƒÆ’Ã‚Â¯Ãƒâ€šÃ‚Â¸Ãƒâ€šÃ‚Â', const Color(0xFF00838F), const Color(0xFFE5F8FA)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã¢â‚¬â„¢Ãƒâ€¦Ã‚Â¸', const Color(0xFFF9A825), const Color(0xFFFFF8E1)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚Â§Ãƒâ€šÃ‚Â©', const Color(0xFF3949AB), const Color(0xFFE9EDFF)),
  ];
  final index = name.runes.fold<int>(0, (total, rune) => total + rune) % fallback.length;
  return fallback[index];
}

Map<String, SubjectVisual> buildSubjectVisuals(Iterable<String> subjects) {
  final pool = <SubjectVisual>[
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒâ€¹Ã…â€œ', const Color(0xFF5B43C8), const Color(0xFFEDE9FF)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â', const Color(0xFF2E7D32), const Color(0xFFEAF7EC)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢', const Color(0xFFEF6C00), const Color(0xFFFFF1E2)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢', const Color(0xFFD84315), const Color(0xFFFFECE6)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚Â§Ãƒâ€šÃ‚Â ', const Color(0xFF7E57C2), const Color(0xFFF0EAFE)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂºÃƒâ€šÃ‚Â°ÃƒÆ’Ã‚Â¯Ãƒâ€šÃ‚Â¸Ãƒâ€šÃ‚Â', const Color(0xFF00838F), const Color(0xFFE5F8FA)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã¢â‚¬â„¢Ãƒâ€¦Ã‚Â¸', const Color(0xFFF9A825), const Color(0xFFFFF8E1)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚Â§Ãƒâ€šÃ‚Â©', const Color(0xFF3949AB), const Color(0xFFE9EDFF)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚Â§Ãƒâ€šÃ‚Â®', const Color(0xFF6D4C41), const Color(0xFFF3ECE9)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬ÂÃƒâ€šÃ‚ÂºÃƒÆ’Ã‚Â¯Ãƒâ€šÃ‚Â¸Ãƒâ€šÃ‚Â', const Color(0xFF00897B), const Color(0xFFE6F7F4)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã‚ÂºÃƒâ€¦Ã‚Â¸', const Color(0xFF039BE5), const Color(0xFFE6F6FF)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â½Ãƒâ€šÃ‚Â¬', const Color(0xFFAD1457), const Color(0xFFFFE8F2)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒâ€¦Ã‚Â¡', const Color(0xFF546E7A), const Color(0xFFEAF0F3)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Å“Ãƒâ€šÃ‚ÂÃƒÆ’Ã‚Â¯Ãƒâ€šÃ‚Â¸Ãƒâ€šÃ‚Â', const Color(0xFFF4511E), const Color(0xFFFFEEE8)),
    ('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â½Ãƒâ€šÃ‚Â¹', const Color(0xFF1E88E5), const Color(0xFFE8F3FF)),
  ];

  int primaryColorKey(SubjectVisual style) => style.$2.toARGB32();

  final result = <String, SubjectVisual>{};
  final usedPrimaryColors = <int>{};
  final orderedSubjects = subjects.toSet().toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  for (final subject in orderedSubjects) {
    final preferred = _baseSubjectStyle(subject);
    final preferredKey = primaryColorKey(preferred);
    if (!usedPrimaryColors.contains(preferredKey)) {
      result[subject] = preferred;
      usedPrimaryColors.add(preferredKey);
      continue;
    }

    final seed = subject.toLowerCase().runes.fold<int>(0, (sum, rune) => sum + rune);
    for (var offset = 0; offset < pool.length; offset++) {
      final candidate = pool[(seed + offset) % pool.length];
      final candidateKey = primaryColorKey(candidate);
      if (!usedPrimaryColors.contains(candidateKey)) {
        result[subject] = candidate;
        usedPrimaryColors.add(candidateKey);
        break;
      }
    }

    result.putIfAbsent(subject, () => preferred);
  }

  return result;
}

SubjectVisual subjectStyle(String subject, Map<String, SubjectVisual> subjectVisuals) {
  return subjectVisuals[subject] ?? _baseSubjectStyle(subject);
}

class MyProgressApp extends StatefulWidget {
  const MyProgressApp({super.key});

  @override
  State<MyProgressApp> createState() => _MyProgressAppState();
}

class _MyProgressAppState extends State<MyProgressApp> {
  String _studentName = '';
  String _studentGender = '';
  String _studentTheme = '';
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    Future<void>.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      setState(() => _showSplash = false);
    });
  }

  Future<void> _loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _studentName = preferences.getString('student_name') ?? '';
      _studentGender = preferences.getString('student_gender') ?? '';
      _studentTheme = preferences.getString('student_theme') ?? '';
    });
  }

  void _handleProfileChanged(String name, String gender, String theme) {
    if (!mounted) return;
    setState(() {
      _studentName = name;
      _studentGender = gender;
      _studentTheme = theme;
    });
  }

  @override
  Widget build(BuildContext context) {
    final normalizedGender = normalizeGender(_studentGender);
    final normalizedTheme = normalizeThemeForGender(normalizedGender, _studentTheme);
    final palette = paletteForProfile(normalizedGender, normalizedTheme);

    return MaterialApp(
      title: 'MyProgress',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: palette.seedColor,
        ),
        scaffoldBackgroundColor: palette.scaffoldBackground,
        appBarTheme: AppBarTheme(
          centerTitle: true,
          toolbarHeight: 66,
          elevation: 0,
          backgroundColor: palette.seedColor,
          foregroundColor: Colors.white,
          titleTextStyle: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shadowColor: palette.cardShadow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDesignTokens.cardRadius)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDesignTokens.buttonRadius),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDesignTokens.buttonRadius),
            ),
            side: BorderSide(color: palette.seedColor.withValues(alpha: 0.3)),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDesignTokens.buttonRadius),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDesignTokens.inputRadius),
            borderSide: BorderSide(color: palette.seedColor.withValues(alpha: 0.16)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDesignTokens.inputRadius),
            borderSide: BorderSide(color: palette.seedColor.withValues(alpha: 0.16)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDesignTokens.inputRadius),
            borderSide: BorderSide(color: palette.seedColor.withValues(alpha: 0.45), width: 1.6),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        textTheme: ThemeData.light().textTheme.apply(fontFamily: 'sans-serif'),
        navigationBarTheme: NavigationBarThemeData(
          height: 84,
          backgroundColor: Colors.white,
          indicatorColor: palette.navIndicator,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontSize: 14,
              fontWeight: states.contains(WidgetState.selected) ? FontWeight.w900 : FontWeight.w700,
              color: states.contains(WidgetState.selected)
                  ? palette.navSelectedText
                  : const Color(0xFF77758A),
            );
          }),
        ),
      ),
      home: _showSplash
          ? Scaffold(
              backgroundColor: const Color(0xFF4B91E6),
              body: SizedBox.expand(
                child: SafeAssetImage(
                  assetPath: 'assets/images/flash.png',
                  fit: BoxFit.fill,
                ),
              ),
            )
          : MyProgressHome(
              initialStudentName: _studentName,
              initialStudentGender: _studentGender,
              initialStudentTheme: _studentTheme,
              onProfileChanged: _handleProfileChanged,
            ),
    );
  }
}

class MyProgressHome extends StatefulWidget {
  final String initialStudentName;
  final String initialStudentGender;
  final String initialStudentTheme;
  final void Function(String name, String gender, String theme) onProfileChanged;

  const MyProgressHome({
    super.key,
    required this.initialStudentName,
    required this.initialStudentGender,
    required this.initialStudentTheme,
    required this.onProfileChanged,
  });

  @override
  State<MyProgressHome> createState() => _MyProgressHomeState();
}

class _MyProgressHomeState extends State<MyProgressHome> {
  int _selectedTab = 0;
  String _studentName = '';
  String _studentGender = '';
  String _studentTheme = '';
  List<String> _subjects = [];
  List<Map<String, dynamic>> _examDefinitions = [];
  List<Map<String, dynamic>> _exams = [];
  String _selectedYear = '';
  String _selectedTerm = '';

  static const List<String> _terms = ['Term 1', 'Term 2', 'Term 3'];

  @override
  void initState() {
    super.initState();
    _studentName = widget.initialStudentName;
    _studentGender = widget.initialStudentGender;
    _studentTheme = widget.initialStudentTheme;
    _loadData();
  }

  Future<void> _loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final examJson = preferences.getStringList('exams') ?? [];
    final definitionJson = preferences.getStringList('exam_definitions') ?? [];
    setState(() {
      _studentName = preferences.getString('student_name') ?? _studentName;
      _studentGender = preferences.getString('student_gender') ?? _studentGender;
      _studentTheme = preferences.getString('student_theme') ?? _studentTheme;
      _subjects = preferences.getStringList('subjects') ?? [];
      _examDefinitions = definitionJson.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
      _exams = examJson.map((item) {
        final exam = jsonDecode(item) as Map<String, dynamic>;
        exam['year'] ??= _currentYear;
        exam['year'] = exam['year'].toString().split('/').first;
        exam['term'] ??= 'Term 1';
        exam['max'] ??= 100;
        exam['title'] ??= exam['subject'] ?? 'Result';
        final parsedMark = double.tryParse(exam['mark'].toString());
        exam['mark'] = parsedMark ?? 0;
        final grade = exam['grade']?.toString().trim() ?? '';
        exam['grade'] = grade.toUpperCase();
        return exam;
      }).toList();
      for (final definition in _examDefinitions) {
        definition['year'] = definition['year'].toString().split('/').first;
      }
      if (_examDefinitions.isEmpty) {
        final seen = <String>{};
        for (final exam in _exams) {
          final key = '${exam['subject']}|${exam['year']}|${exam['term']}|${exam['title']}';
          if (seen.add(key)) {
            _examDefinitions.add({
              'id': 'migrated-$key',
              'subject': exam['subject'],
              'year': exam['year'],
              'term': exam['term'],
              'title': exam['title'],
            });
          }
        }
      }
      if (_exams.isNotEmpty) {
        _selectedYear = _exams.first['year'].toString();
        _selectedTerm = _exams.first['term'].toString();
      } else if (_examDefinitions.isNotEmpty) {
        _selectedYear = _examDefinitions.first['year'].toString();
        _selectedTerm = _examDefinitions.first['term'].toString();
      } else {
        _selectedYear = _currentYear;
        _selectedTerm = 'Term 1';
      }
    });
    await _ensureStudentProfile();
  }

  Future<void> _ensureStudentProfile() async {
    if (_studentName.trim().isNotEmpty &&
        (_studentGender == 'male' || _studentGender == 'female')) {
      if (_studentTheme.isEmpty) {
        final theme = defaultThemeForGender(_studentGender);
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString('student_theme', theme);
        if (!mounted) return;
        setState(() => _studentTheme = theme);
        widget.onProfileChanged(_studentName, _studentGender, theme);
      }
      return;
    }

    final controller = TextEditingController(text: _studentName);
    String selectedGender = _studentGender;

    final profile = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          backgroundColor: Colors.white,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Let's get started! ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã¢â‚¬â„¢Ãƒâ€¦Ã‚Â¸",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF30304A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Enter your name',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onSubmitted: (_) {},
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('I am a Girl ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã¢â‚¬â„¢Ãƒâ€šÃ‚Â¸'),
                          selected: selectedGender == 'female',
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                          onSelected: (_) => setDialogState(() => selectedGender = 'female'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: const Text('I am a Boy ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â¡ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬'),
                          selected: selectedGender == 'male',
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                          onSelected: (_) => setDialogState(() => selectedGender = 'male'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          minimumSize: const Size(74, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          final name = controller.text.trim();
                          if (name.isEmpty ||
                              (selectedGender != 'male' && selectedGender != 'female')) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Enter name and choose Girl or Boy')),
                            );
                            return;
                          }
                          Navigator.pop(context, {'name': name, 'gender': selectedGender});
                        },
                        child: const Text('Start'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (profile == null) return;
    final preferences = await SharedPreferences.getInstance();
    final name = profile['name']!;
    final gender = normalizeGender(profile['gender']!);
    final theme = defaultThemeForGender(gender);
    await preferences.setString('student_name', name);
    await preferences.setString('student_gender', gender);
    await preferences.setString('student_theme', theme);
    if (!mounted) return;
    setState(() {
      _studentName = name;
      _studentGender = gender;
      _studentTheme = theme;
    });
    widget.onProfileChanged(name, gender, theme);
  }

  Future<void> _openSettings() async {
    final controller = TextEditingController(text: _studentName);
    var selectedGender = normalizeGender(_studentGender);
    var selectedTheme = normalizeThemeForGender(selectedGender, _studentTheme);

    final updated = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 14),
                const Text('I am a', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Girl ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã¢â‚¬â„¢Ãƒâ€šÃ‚Â¸'),
                        selected: selectedGender == 'female',
                        onSelected: (_) {
                          setDialogState(() {
                            selectedGender = 'female';
                            selectedTheme = normalizeThemeForGender(selectedGender, selectedTheme);
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Boy ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€¦Ã‚Â¡ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬'),
                        selected: selectedGender == 'male',
                        onSelected: (_) {
                          setDialogState(() {
                            selectedGender = 'male';
                            selectedTheme = normalizeThemeForGender(selectedGender, selectedTheme);
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Theme', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: themeOptionsForGender(selectedGender).map((theme) {
                    return ChoiceChip(
                      label: Text(themeLabel(theme)),
                      selected: selectedTheme == theme,
                      onSelected: (_) => setDialogState(() => selectedTheme = theme),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                const Text('Data backup', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _exportAppData,
                        icon: const Icon(Icons.upload_file_rounded),
                        label: const Text('Export'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _importAppData,
                        icon: const Icon(Icons.download_rounded),
                        label: const Text('Import'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your name')));
                  return;
                }
                Navigator.pop(context, {
                  'name': name,
                  'gender': selectedGender,
                  'theme': selectedTheme,
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (updated == null) return;
    final preferences = await SharedPreferences.getInstance();
    final name = updated['name']!.trim();
    final gender = normalizeGender(updated['gender']!);
    final theme = normalizeThemeForGender(gender, updated['theme'] ?? '');
    await preferences.setString('student_name', name);
    await preferences.setString('student_gender', gender);
    await preferences.setString('student_theme', theme);
    if (!mounted) return;
    setState(() {
      _studentName = name;
      _studentGender = gender;
      _studentTheme = theme;
    });
    widget.onProfileChanged(name, gender, theme);
  }

  List<Map<String, dynamic>> _mapListFromBackup(dynamic value) {
    if (value is! List) return [];
    final list = <Map<String, dynamic>>[];
    for (final item in value) {
      if (item is Map) list.add(Map<String, dynamic>.from(item));
    }
    return list;
  }

  Future<void> _exportAppData() async {
    final payload = <String, dynamic>{
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'student_name': _studentName,
      'student_gender': normalizeGender(_studentGender),
      'student_theme': normalizeThemeForGender(normalizeGender(_studentGender), _studentTheme),
      'subjects': _subjects,
      'exams': _exams,
      'exam_definitions': _examDefinitions,
    };

    final jsonText = const JsonEncoder.withIndent('  ').convert(payload);
    final bytes = Uint8List.fromList(utf8.encode(jsonText));
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final fileName = 'myprogress-backup-$timestamp.json';
    final exportAction = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('Share backup file'),
              onTap: () => Navigator.pop(context, 'share'),
            ),
            ListTile(
              leading: const Icon(Icons.save_alt_rounded),
              title: const Text('Save backup file'),
              onTap: () => Navigator.pop(context, 'save'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || exportAction == null) return;

    if (exportAction == 'save') {
      final savedPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save backup file',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );
      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup file exported')));
      }
      return;
    }

    Rect? sharePositionOrigin;
    final box = context.findRenderObject();
    if (box is RenderBox) {
      sharePositionOrigin = box.localToGlobal(Offset.zero) & box.size;
    }

    final result = await SharePlus.instance.share(ShareParams(
      text: 'MyProgress backup file',
      files: [XFile.fromData(bytes, mimeType: 'application/json', name: fileName)],
      sharePositionOrigin: sharePositionOrigin,
    ));

    if (result.status == ShareResultStatus.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup file exported')));
    }
  }

  Future<void> _importAppData() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;

    final bytes = picked.files.single.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not read the selected file')));
      }
      return;
    }

    final decodedText = utf8.decode(bytes, allowMalformed: true);
    dynamic parsed;
    try {
      parsed = jsonDecode(decodedText);
    } on FormatException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid JSON backup file')));
      }
      return;
    }
    if (parsed is! Map<String, dynamic>) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid backup format')));
      }
      return;
    }

    final importedName = (parsed['student_name'] ?? '').toString().trim();
    final rawGender = (parsed['student_gender'] ?? '').toString().toLowerCase();
    final importedGender = (rawGender == 'female' || rawGender == 'male')
        ? rawGender
        : normalizeGender(_studentGender);
    final importedTheme = normalizeThemeForGender(importedGender, (parsed['student_theme'] ?? '').toString());
    final importedSubjects = (parsed['subjects'] is List)
        ? (parsed['subjects'] as List)
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList()
        : <String>[];
    final importedExams = _mapListFromBackup(parsed['exams']).map((exam) {
      final item = Map<String, dynamic>.from(exam);
      item['id'] = item['id']?.toString().isNotEmpty == true
          ? item['id'].toString()
          : DateTime.now().microsecondsSinceEpoch.toString();
      item['subject'] = item['subject']?.toString().trim().isNotEmpty == true
          ? item['subject'].toString().trim()
          : 'Subject';
      item['year'] = (item['year'] ?? _currentYear).toString().split('/').first;
      item['term'] = (item['term'] ?? 'Term 1').toString();
      item['max'] = 100;
      item['title'] = (item['title'] ?? item['subject']).toString();
      item['mark'] = double.tryParse(item['mark'].toString()) ?? 0;
      item['grade'] = item['grade']?.toString().trim().toUpperCase() ?? '';
      return item;
    }).toList();
    final importedDefinitions = _mapListFromBackup(parsed['exam_definitions']).map((definition) {
      final item = Map<String, dynamic>.from(definition);
      item['id'] = item['id']?.toString().isNotEmpty == true
          ? item['id'].toString()
          : DateTime.now().microsecondsSinceEpoch.toString();
      item['subject'] = item['subject']?.toString().trim().isNotEmpty == true
          ? item['subject'].toString().trim()
          : 'Subject';
      item['year'] = (item['year'] ?? _currentYear).toString().split('/').first;
      item['term'] = (item['term'] ?? 'Term 1').toString();
      item['title'] = (item['title'] ?? item['subject']).toString();
      return item;
    }).toList();

    final preferences = await SharedPreferences.getInstance();
    final finalName = importedName.isNotEmpty ? importedName : _studentName;
    final finalGender = importedGender;
    final finalTheme = importedTheme.isNotEmpty ? importedTheme : defaultThemeForGender(finalGender);

    await preferences.setString('student_name', finalName);
    await preferences.setString('student_gender', finalGender);
    await preferences.setString('student_theme', finalTheme);
    await preferences.setStringList('subjects', importedSubjects);
    await preferences.setStringList('exams', importedExams.map((exam) => jsonEncode(exam)).toList());
    await preferences.setStringList(
      'exam_definitions',
      importedDefinitions.map((definition) => jsonEncode(definition)).toList(),
    );

    if (!mounted) return;
    setState(() {
      _studentName = finalName;
      _studentGender = finalGender;
      _studentTheme = finalTheme;
      _subjects = importedSubjects;
      _exams = importedExams;
      _examDefinitions = importedDefinitions;
      if (_exams.isNotEmpty) {
        _selectedYear = _exams.first['year'].toString();
        _selectedTerm = _exams.first['term'].toString();
      } else if (_examDefinitions.isNotEmpty) {
        _selectedYear = _examDefinitions.first['year'].toString();
        _selectedTerm = _examDefinitions.first['term'].toString();
      } else {
        _selectedYear = _currentYear;
        _selectedTerm = 'Term 1';
      }
    });
    widget.onProfileChanged(finalName, finalGender, finalTheme);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup imported successfully')));
  }

  String get _currentYear => DateTime.now().year.toString();

  List<String> get _yearOptions {
    final firstYear = 2020;
    final lastYear = DateTime.now().year + 1;
    final years = <String>{};
    for (var year = lastYear; year >= firstYear; year--) {
      years.add(year.toString());
    }
    for (final exam in <Map<String, dynamic>>[..._exams, ..._examDefinitions]) {
      final year = exam['year'].toString().split('/').first;
      final value = int.tryParse(year);
      if (value != null && value >= firstYear) years.add(value.toString());
    }
    return years.toList()..sort((a, b) => b.compareTo(a));
  }

  List<String> get _termsForSelectedYear {
    final source = _examDefinitions.isNotEmpty ? _examDefinitions : _exams;
    final terms = source
        .where((exam) => exam['year'].toString() == _selectedYear)
        .map((exam) => exam['term'].toString())
        .toSet()
        .toList();
    terms.sort((a, b) {
      final aNumber = int.tryParse(a.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final bNumber = int.tryParse(b.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      return bNumber.compareTo(aNumber);
    });
    if (terms.isEmpty) return _terms;
    return terms;
  }

  List<Map<String, dynamic>> get _filteredExams {
    return _exams.where((exam) {
      return exam['year'].toString() == _selectedYear && exam['term'].toString() == _selectedTerm;
    }).toList();
  }

  Future<void> _saveData() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('subjects', _subjects);
    await preferences.setStringList(
      'exam_definitions',
      _examDefinitions.map((exam) => jsonEncode(exam)).toList(),
    );
    await preferences.setStringList(
      'exams',
      _exams.map((exam) => jsonEncode(exam)).toList(),
    );
  }

  Future<void> _addSubject() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add subject'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'For example: Mathematics'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final trimmed = name.trim();
    if (_subjects.any((subject) => subject.toLowerCase() == trimmed.toLowerCase())) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That subject already exists')));
      }
      return;
    }
    setState(() => _subjects.add(trimmed));
    await _saveData();
  }

  Future<void> _deleteSubject(String name) async {
    setState(() {
      _subjects.remove(name);
      _exams.removeWhere((exam) => exam['subject'] == name);
      _examDefinitions.removeWhere((exam) => exam['subject'] == name);
    });
    await _saveData();
  }

  Future<void> _editSubject(String oldName) async {
    final controller = TextEditingController(text: oldName);
    final updatedName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit subject'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Subject name'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );

    final trimmed = updatedName?.trim() ?? '';
    if (trimmed.isEmpty || trimmed == oldName) return;
    if (_subjects.any((subject) => subject.toLowerCase() == trimmed.toLowerCase() && subject != oldName)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That subject already exists')));
      return;
    }

    setState(() {
      final index = _subjects.indexOf(oldName);
      if (index >= 0) _subjects[index] = trimmed;
      for (final exam in _exams) {
        if (exam['subject'] == oldName) exam['subject'] = trimmed;
      }
      for (final exam in _examDefinitions) {
        if (exam['subject'] == oldName) exam['subject'] = trimmed;
      }
    });
    await _saveData();
  }

  Future<void> _addExam() async {
    if (_subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a subject first')));
      setState(() => _selectedTab = 1);
      return;
    }

    String subject = _subjects.first;
    String year = _selectedYear.isNotEmpty ? _selectedYear : _currentYear;
    String term = _selectedTerm.isNotEmpty ? _selectedTerm : 'Term 1';
    final titleController = TextEditingController();

    final definition = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add exam'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: subject,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: _subjects.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => subject = value); },
            ),
            DropdownButtonFormField<String>(
              initialValue: year,
              decoration: const InputDecoration(labelText: 'Year'),
              items: _yearOptions.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => year = value); },
            ),
            DropdownButtonFormField<String>(
              initialValue: term,
              decoration: const InputDecoration(labelText: 'Term'),
              items: const ['Term 1', 'Term 2', 'Term 3'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => term = value); },
            ),
            TextField(controller: titleController, autofocus: true, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Exam name', hintText: 'For example: Mid Term')),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) return;
              Navigator.pop(context, {'id': DateTime.now().millisecondsSinceEpoch.toString(), 'subject': subject, 'year': year, 'term': term, 'title': title});
            }, child: const Text('Add exam')),
          ],
        ),
      ),
    );

    if (definition == null) return;
    setState(() {
      _examDefinitions.insert(0, definition);
      _selectedYear = definition['year'].toString();
      _selectedTerm = definition['term'].toString();
    });
    await _saveData();
  }

  Future<void> _addResult() async {
    if (_subjects.isEmpty) {
      final controller = TextEditingController();
      final subjectName = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Add your first subject'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Subject name', hintText: 'For example: Mathematics'),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Add subject')),
          ],
        ),
      );
      final trimmed = subjectName?.trim() ?? '';
      if (trimmed.isEmpty) return;
      if (_subjects.any((subject) => subject.toLowerCase() == trimmed.toLowerCase())) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('That subject already exists')));
        return;
      }
      setState(() => _subjects.add(trimmed));
      await _saveData();
    }

    String year = _selectedYear.isNotEmpty ? _selectedYear : _currentYear;
    String term = _selectedTerm.isNotEmpty ? _selectedTerm : 'Term 1';
    String subject = _subjects.first;
    final markController = TextEditingController();

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add result'),
            content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: year,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Year'),
                items: _yearOptions.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => year = value);
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: term,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Term'),
                items: _terms.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => term = value);
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: subject,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Subject'),
                items: _subjects.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => subject = value);
                },
              ),
              TextField(
                controller: markController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Marks or grade',
                  hintText: '0-100 or A+, A, B+, B, B-, C',
                ),
              ),
            ])),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(onPressed: () {
                final score = parseScoreInput(markController.text);
                if (score == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter 0-100 or a grade like A+, A, B+, B, B-, C')),
                  );
                  return;
                }

                Navigator.pop(context, {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'subject': subject,
                  'year': year,
                  'term': term,
                  'title': subject,
                  'mark': score['mark'],
                  'grade': score['grade'],
                  'max': 100,
                });
              }, child: const Text('Save result')),
            ],
          );
        },
      ),
    );

    if (result == null) return;
    setState(() {
      _exams.insert(0, result);
      _selectedYear = result['year'].toString();
      _selectedTerm = result['term'].toString();
    });
    await _saveData();
  }

  Future<void> _deleteExam(Map<String, dynamic> exam) async {
    setState(() => _exams.removeWhere((item) => item['id'] == exam['id']));
    await _saveData();
  }

  Future<void> _editResult(Map<String, dynamic> result) async {
    if (_subjects.isEmpty) return;
    String year = result['year'].toString();
    String term = result['term'].toString();
    String subject = result['subject'].toString();
    final existingGrade = result['grade']?.toString().trim() ?? '';
    final markController = TextEditingController(
      text: existingGrade.isNotEmpty ? existingGrade : result['mark'].toString(),
    );

    final edited = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit result'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: year,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Year'),
                  items: _yearOptions.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => year = value);
                  },
                ),
                DropdownButtonFormField<String>(
                  initialValue: term,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Term'),
                  items: _terms.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => term = value);
                  },
                ),
                DropdownButtonFormField<String>(
                  initialValue: _subjects.contains(subject) ? subject : _subjects.first,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Subject'),
                  items: _subjects.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => subject = value);
                  },
                ),
                TextField(
                  controller: markController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Marks or grade',
                    hintText: '0-100 or A+, A, B+, B, B-, C',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final score = parseScoreInput(markController.text);
                if (score == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter 0-100 or a grade like A+, A, B+, B, B-, C')),
                  );
                  return;
                }
                Navigator.pop(context, {
                  'id': result['id'],
                  'subject': subject,
                  'year': year,
                  'term': term,
                  'title': subject,
                  'mark': score['mark'],
                  'grade': score['grade'],
                  'max': 100,
                });
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (edited == null) return;
    setState(() {
      final index = _exams.indexWhere((item) => item['id'] == result['id']);
      if (index >= 0) _exams[index] = edited;
    });
    await _saveData();
  }

  @override
  Widget build(BuildContext context) {
    final subjectsForVisuals = <String>{
      ..._subjects,
      ..._exams.map((exam) => exam['subject'].toString()),
    };
    final subjectVisuals = buildSubjectVisuals(subjectsForVisuals);
    final themePalette = paletteForProfile(
      normalizeGender(_studentGender),
      normalizeThemeForGender(normalizeGender(_studentGender), _studentTheme),
    );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.sizeOf(context).width < 390 ? 108 : 120,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        centerTitle: true,
        title: LayoutBuilder(
          builder: (context, constraints) {
            final imageHeight = MediaQuery.sizeOf(context).width < 390 ? 108.0 : 120.0;
            return SizedBox(
              width: constraints.maxWidth,
              height: imageHeight,
              child: SafeAssetImage(
                assetPath: 'assets/images/shinystars.png',
                width: constraints.maxWidth,
                height: imageHeight,
                fit: BoxFit.fill,
              ),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 24),
            style: const ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(Colors.transparent),
              foregroundColor: WidgetStatePropertyAll(Colors.white),
              overlayColor: WidgetStatePropertyAll(Colors.transparent),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            tooltip: 'Settings',
            onPressed: _openSettings,
          ),
        ],
      ),
      floatingActionButton: _selectedTab == 1
          ? FloatingActionButton.extended(onPressed: _addSubject, heroTag: 'addSubject', icon: const Icon(Icons.add_rounded), label: const Text('Add subject'))
          : _selectedTab == 2
          ? FloatingActionButton.extended(onPressed: _addResult, heroTag: 'addResult', icon: const Icon(Icons.celebration_rounded), label: const Text('Add result'))
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: _FriendlyNavIcon(color: AppDesignTokens.accentSkyBlue, assetPath: 'assets/navigation/home.png'),
            selectedIcon: _FriendlyNavIcon(color: AppDesignTokens.accentSkyBlue, selected: true, assetPath: 'assets/navigation/home.png'),
            label: 'Home',
          ),
          NavigationDestination(
            icon: _FriendlyNavIcon(color: AppDesignTokens.accentPurple, assetPath: 'assets/navigation/subjects.png'),
            selectedIcon: _FriendlyNavIcon(color: AppDesignTokens.accentPurple, selected: true, assetPath: 'assets/navigation/subjects.png'),
            label: 'Subjects',
          ),
          NavigationDestination(
            icon: _FriendlyNavIcon(color: AppDesignTokens.accentCoral, assetPath: 'assets/navigation/results.png'),
            selectedIcon: _FriendlyNavIcon(color: AppDesignTokens.accentCoral, selected: true, assetPath: 'assets/navigation/results.png'),
            label: 'Results',
          ),
        ],
      ),
      body: SafeArea(
        child: _selectedTab == 0
            ? ProgressDashboard(
          exams: _filteredExams,
          studentName: _studentName,
          studentGender: _studentGender,
          selectedYear: _selectedYear,
          selectedTerm: _selectedTerm,
          yearOptions: _yearOptions,
          termOptions: _termsForSelectedYear,
          onYearChanged: (year) => setState(() {
            _selectedYear = year;
            final availableTerms = _termsForSelectedYear;
            if (availableTerms.isNotEmpty) _selectedTerm = availableTerms.first;
          }),
          onTermChanged: (term) => setState(() => _selectedTerm = term),
          subjectVisuals: subjectVisuals,
          themePalette: themePalette,
          onEditProfile: _openSettings,
          onShareProfile: _exportAppData,
        )
            : _selectedTab == 1
            ? SubjectsPage(
          subjects: _subjects,
          exams: _exams,
          onDelete: _deleteSubject,
          onEditSubject: _editSubject,
          onEditResult: _editResult,
          subjectVisuals: subjectVisuals,
        )
            : ExamsPage(exams: _exams, onDelete: _deleteExam, onEdit: _editResult),
      ),
    );
  }
}

class ProgressDashboard extends StatelessWidget {
  final List<Map<String, dynamic>> exams;
  final String studentName;
  final String studentGender;
  final String selectedYear;
  final String selectedTerm;
  final List<String> yearOptions;
  final List<String> termOptions;
  final ValueChanged<String> onYearChanged;
  final ValueChanged<String> onTermChanged;
  final Map<String, SubjectVisual> subjectVisuals;
  final AppThemePalette themePalette;
  final VoidCallback onEditProfile;
  final VoidCallback onShareProfile;

  const ProgressDashboard({
    super.key,
    required this.exams,
    required this.studentName,
    required this.studentGender,
    required this.selectedYear,
    required this.selectedTerm,
    required this.yearOptions,
    required this.termOptions,
    required this.onYearChanged,
    required this.onTermChanged,
    required this.subjectVisuals,
    required this.themePalette,
    required this.onEditProfile,
    required this.onShareProfile,
  });

  @override
  Widget build(BuildContext context) {
    final groupedResults = <String, List<Map<String, dynamic>>>{};
    for (final exam in exams) {
      final subject = exam['subject'].toString();
      groupedResults.putIfAbsent(subject, () => []).add(exam);
    }

    final subjectScores = groupedResults.entries.map((entry) {
      final values = entry.value.map(scoreProgressPercent).toList();
      final value = values.reduce((a, b) => a + b) / values.length;
      final allGrade = entry.value.every((result) {
        final grade = result['grade']?.toString().trim() ?? '';
        return grade.isNotEmpty;
      });

      final display = allGrade
          ? _gradeBarScale[((value / 100) * (_gradeBarScale.length - 1))
          .round()
          .clamp(0, _gradeBarScale.length - 1)]
          : '${value.toStringAsFixed(0)}%';

      return {'subject': entry.key, 'value': value, 'display': display};
    }).toList()
      ..sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));

    final overallAverage = subjectScores.isEmpty
        ? 0.0
        : subjectScores.map((item) => item['value'] as double).reduce((a, b) => a + b) / subjectScores.length;
    final overallColor = overallPerformanceColor(overallAverage);
    final overallMessage = overallPerformanceMessage(overallAverage);
    final greeting = greetingByTime();
    final isFemaleTheme = studentGender.toLowerCase() == 'female';
    final avatarAsset = isFemaleTheme
        ? 'assets/avatars/welcome-girl.png'
        : 'assets/avatars/welcome-boy.png';
    final displayName = studentName.trim().isEmpty ? 'Superstar' : studentName.trim();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [themePalette.dashboardTopBackground, themePalette.dashboardBottomBackground],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [themePalette.dashboardBannerStart, themePalette.dashboardBannerEnd],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: themePalette.cardShadow,
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hi $displayName!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'I am your friendly progress tracker',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  padding: const EdgeInsets.all(3),
                  child: ClipOval(
                    child: SafeAssetImage(assetPath: avatarAsset, fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppDesignTokens.cardRadiusSmall),
              border: Border.all(color: const Color(0xFFE8E3F5)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 430;
                final yearDropdown = DropdownButtonFormField<String>(
                  initialValue: selectedYear.isNotEmpty
                      ? selectedYear
                      : (yearOptions.isNotEmpty ? yearOptions.first : null),
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Year', prefixIcon: Icon(Icons.calendar_month_rounded), border: InputBorder.none),
                  items: yearOptions.map((year) => DropdownMenuItem(value: year, child: Text(year))).toList(),
                  onChanged: (year) {
                    if (year != null) onYearChanged(year);
                  },
                );
                final termDropdown = DropdownButtonFormField<String>(
                  initialValue: selectedTerm.isNotEmpty
                      ? selectedTerm
                      : (termOptions.isNotEmpty ? termOptions.first : null),
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Term', prefixIcon: Icon(Icons.school_rounded), border: InputBorder.none),
                  items: termOptions.map((term) => DropdownMenuItem(value: term, child: Text(term))).toList(),
                  onChanged: (term) {
                    if (term != null) onTermChanged(term);
                  },
                );

                if (isCompact) {
                  return Column(
                    children: [
                      yearDropdown,
                      const SizedBox(height: 8),
                      termDropdown,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: yearDropdown),
                    const SizedBox(width: 8),
                    Expanded(child: termDropdown),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFFFFCF5)],
              ),
              borderRadius: BorderRadius.circular(AppDesignTokens.cardRadius),
              border: Border.all(color: const Color(0xFFE9E5F8)),
              boxShadow: [
                BoxShadow(
                  color: themePalette.cardShadow.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Keep this summary card content-sized: avoid Spacer/Expanded so
                // it does not stretch vertically and create empty areas.
                final ringSize = constraints.maxWidth < 430 ? 116.0 : 128.0;
                final trophySize = constraints.maxWidth < 430 ? 112.0 : 124.0;
                final ringTextSize = constraints.maxWidth < 430 ? 38.0 : 42.0;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 7),
                        Text(
                          'Your Overall Progress',
                          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF252438)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: AnimatedProgressRing(
                              percent: overallAverage,
                              color: overallColor,
                              trackColor: const Color(0xFFE8F6EA),
                              size: ringSize,
                              strokeWidth: 10,
                              textStyle: TextStyle(
                                fontSize: ringTextSize,
                                fontWeight: FontWeight.w900,
                                color: overallColor,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: trophySize,
                                height: trophySize,
                                child: SafeAssetImage(assetPath: 'assets/rewards/throphy.png', fit: BoxFit.contain),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                decoration: BoxDecoration(
                                  color: overallColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  overallMessage,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: overallColor,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Color(0xFFE9E5F8)),
              borderRadius: BorderRadius.circular(AppDesignTokens.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  SafeAssetImage(assetPath: 'assets/rewards/medal.png', width: 28, height: 28),
                  const SizedBox(width: 8),
                  const Text('Subject Performance', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF252438))),
                ]),
                const SizedBox(height: 16),
                if (subjectScores.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F5FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Add subjects first, then add results to see your summary bars here.',
                      style: TextStyle(
                        color: Color(0xFF6658D3),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  for (final item in subjectScores)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Builder(builder: (context) {
                        final subjectName = item['subject'].toString();
                        final scoreValue = item['value'] as double;
                        final scoreLabel = item['display'].toString();
                        final style = subjectStyle(subjectName, subjectVisuals);
                        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Expanded(
                              child: Row(children: [
                                SubjectAssetIcon(subject: subjectName, size: 26),
                                const SizedBox(width: 6),
                                Expanded(child: Text(subjectName, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, color: style.$2))),
                              ]),
                            ),
                            Text(scoreLabel, style: TextStyle(fontWeight: FontWeight.w900, color: style.$2)),
                          ]),
                          const SizedBox(height: 7),
                          AnimatedProgressPill(
                            value: (scoreValue.clamp(0, 100)) / 100,
                            backgroundColor: style.$3,
                            color: style.$2,
                            minHeight: 12,
                          ),
                        ]);
                      }),
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class SubjectsPage extends StatelessWidget {
  final List<String> subjects;
  final List<Map<String, dynamic>> exams;
  final ValueChanged<String> onDelete;
  final ValueChanged<String> onEditSubject;
  final ValueChanged<Map<String, dynamic>> onEditResult;
  final Map<String, SubjectVisual> subjectVisuals;

  const SubjectsPage({
    super.key,
    required this.subjects,
    required this.exams,
    required this.onDelete,
    required this.onEditSubject,
    required this.onEditResult,
    required this.subjectVisuals,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEAF7FF), Color(0xFFFFFBF2)]),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
        children: [
          if (subjects.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDesignTokens.cardRadius),
                border: Border.all(color: const Color(0xFFE8E3F5)),
              ),
              child: const Column(children: [
                Text('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸ÃƒÂ¢Ã¢â€šÂ¬Ã…â€œÃƒâ€¦Ã‚Â¡', style: TextStyle(fontSize: 58)),
                SizedBox(height: 12),
                Text('No subjects yet', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('Tap ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã¢â‚¬Å“Add subjectÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â to begin!', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF77758A))),
              ]),
            )
          else
            for (var index = 0; index < subjects.length; index++)
              Builder(builder: (context) {
                final subject = subjects[index];
                final subjectResults = exams.where((exam) => exam['subject'] == subject).toList();
                final count = subjectResults.length;
                final style = subjectStyle(subject, subjectVisuals);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: style.$3,
                    borderRadius: BorderRadius.circular(AppDesignTokens.cardRadiusSmall),
                    border: Border.all(color: style.$2.withValues(alpha: 0.18), width: 2),
                  ),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                    childrenPadding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDesignTokens.cardRadiusSmall),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDesignTokens.cardRadiusSmall),
                    ),
                    leading: Container(width: 58, height: 58, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), alignment: Alignment.center, child: SubjectAssetIcon(subject: subject, size: 38)),
                    title: Text(subject, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: style.$2)),
                    subtitle: Text('$count result${count == 1 ? '' : 's'}', style: const TextStyle(fontSize: 12, color: Color(0xFF77758A), fontWeight: FontWeight.w600)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit_rounded), tooltip: 'Edit subject', onPressed: () => onEditSubject(subject)),
                        IconButton(icon: const Icon(Icons.delete_outline_rounded), tooltip: 'Delete subject', onPressed: () => onDelete(subject)),
                        const Icon(Icons.expand_more_rounded),
                      ],
                    ),
                    children: [
                      if (subjectResults.isEmpty)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text('No results yet', style: TextStyle(color: Color(0xFF77758A))),
                          ),
                        )
                      else
                        ...subjectResults.map((result) {
                          final progressValue = scoreProgressPercent(result);
                          final hasGrade = (result['grade']?.toString().trim() ?? '').isNotEmpty;
                          return Container(
                            margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppDesignTokens.buttonRadius),
                              border: Border.all(color: style.$2.withValues(alpha: 0.15)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 38,
                                  child: Row(
                                    children: [
                                      Text('${result['year']} ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢ ${result['term']}', style: const TextStyle(fontSize: 12, color: Color(0xFF77758A))),
                                      const Spacer(),
                                      Text(formatScore(result), style: TextStyle(fontWeight: FontWeight.w900, color: style.$2)),
                                      IconButton(
                                        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.edit_rounded, size: 20),
                                        tooltip: 'Edit result',
                                        onPressed: () => onEditResult(result),
                                      ),
                                    ],
                                  ),
                                ),
                                AnimatedProgressPill(
                                  minHeight: 10,
                                  value: progressValue / 100,
                                  backgroundColor: style.$3,
                                  color: style.$2,
                                ),
                                if (hasGrade)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                      'C-  C  C+  B-  B  B+  A-  A  A+',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF77758A),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                );
              }),
        ],
      ),
    );
  }
}

class ExamsPage extends StatelessWidget {
  final List<Map<String, dynamic>> exams;
  final ValueChanged<Map<String, dynamic>> onDelete;
  final ValueChanged<Map<String, dynamic>> onEdit;

  const ExamsPage({super.key, required this.exams, required this.onDelete, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    if (exams.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF7FF), Color(0xFFFFFBF2)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDesignTokens.cardRadius),
                border: Border.all(color: const Color(0xFFE8E3F5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SafeAssetImage(
                    assetPath: 'assets/navigation/results.png',
                    width: 58,
                    height: 58,
                  ),
                  const SizedBox(height: 12),
                  const Text('No results yet', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã¢â‚¬Å“Add resultÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â to begin!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF77758A)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final entries = <Widget>[
      const Padding(
        padding: EdgeInsets.fromLTRB(0, 16, 0, 12),
        child: Row(children: [
          Text('ÃƒÆ’Ã‚Â°Ãƒâ€¦Ã‚Â¸Ãƒâ€šÃ‚ÂÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦', style: TextStyle(fontSize: 24)),
          SizedBox(width: 8),
          Text('Your achievements', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF29263D))),
        ]),
      ),
    ];
    for (final exam in exams) {
      final style = _baseSubjectStyle(exam['subject'].toString());
      entries.add(Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDesignTokens.cardRadiusSmall),
          border: Border.all(color: style.$2.withValues(alpha: 0.20), width: 1.5),
          boxShadow: [BoxShadow(color: style.$2.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          leading: Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: style.$3, borderRadius: BorderRadius.circular(16)),
            alignment: Alignment.center,
            child: SubjectAssetIcon(subject: exam['subject'].toString(), size: 34),
          ),
          title: Text(exam['subject'].toString(), style: TextStyle(fontWeight: FontWeight.w900, color: style.$2)),
          subtitle: Text('${exam['year']} ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¢ ${exam['term']}', style: const TextStyle(color: Color(0xFF77758A), fontWeight: FontWeight.w600)),
          trailing: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 0,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: style.$3, borderRadius: BorderRadius.circular(20)),
                child: Text(formatScore(exam), style: TextStyle(fontWeight: FontWeight.w900, color: style.$2)),
              ),
              IconButton(icon: const Icon(Icons.edit_rounded), tooltip: 'Edit marks', onPressed: () => onEdit(exam)),
              IconButton(icon: const Icon(Icons.delete_outline_rounded), tooltip: 'Delete marks', onPressed: () => onDelete(exam)),
            ],
          ),
        ),
      ));
    }

    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF4F9FF), Color(0xFFFFF8F2)])),
      child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 110), children: entries),
    );
  }
}
