class HandwritingStyle {
  final String fontName;
  final double fontSize;
  final double slantAngle;
  final double spacingDensity;
  final double randomnessLevel;
  final double inkDensity;

  HandwritingStyle({
    this.fontName = 'Caveat',
    this.fontSize = 24.0,
    this.slantAngle = 0.0,
    this.spacingDensity = 1.0,
    this.randomnessLevel = 0.5,
    this.inkDensity = 1.0,
  });

  HandwritingStyle copyWith({
    String? fontName,
    double? fontSize,
    double? slantAngle,
    double? spacingDensity,
    double? randomnessLevel,
    double? inkDensity,
  }) {
    return HandwritingStyle(
      fontName: fontName ?? this.fontName,
      fontSize: fontSize ?? this.fontSize,
      slantAngle: slantAngle ?? this.slantAngle,
      spacingDensity: spacingDensity ?? this.spacingDensity,
      randomnessLevel: randomnessLevel ?? this.randomnessLevel,
      inkDensity: inkDensity ?? this.inkDensity,
    );
  }
}
