enum PageTemplateType {
  blank,
  notebook,
  exam,
}

class PageTemplate {
  final PageTemplateType type;
  final double marginTop;
  final double marginBottom;
  final double marginLeft;
  final double marginRight;
  final double lineSpacing;
  final bool showLines;
  final bool showMargins;

  PageTemplate({
    required this.type,
    this.marginTop = 50.0,
    this.marginBottom = 50.0,
    this.marginLeft = 50.0,
    this.marginRight = 50.0,
    this.lineSpacing = 30.0,
    this.showLines = false,
    this.showMargins = false,
  });

  factory PageTemplate.blank() {
    return PageTemplate(type: PageTemplateType.blank);
  }

  factory PageTemplate.notebook() {
    return PageTemplate(
      type: PageTemplateType.notebook,
      marginTop: 80.0,
      marginLeft: 80.0,
      showLines: true,
      showMargins: true,
    );
  }

  factory PageTemplate.exam() {
    return PageTemplate(
      type: PageTemplateType.exam,
      marginTop: 60.0,
      marginLeft: 60.0,
      marginRight: 60.0,
      lineSpacing: 40.0,
      showLines: true,
      showMargins: true,
    );
  }
}
