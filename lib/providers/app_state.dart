import 'package:flutter/foundation.dart';
import '../models/handwriting_style.dart';
import '../models/page_template.dart';

class AppState extends ChangeNotifier {
  String _text = '';
  HandwritingStyle _style = HandwritingStyle();
  PageTemplate _template = PageTemplate.blank();

  String get text => _text;
  HandwritingStyle get style => _style;
  PageTemplate get template => _template;

  void setText(String newText) {
    _text = newText;
    notifyListeners();
  }

  void updateStyle(HandwritingStyle newStyle) {
    _style = newStyle;
    notifyListeners();
  }

  void updateTemplate(PageTemplate newTemplate) {
    _template = newTemplate;
    notifyListeners();
  }

  void resetToDefault() {
    _style = HandwritingStyle();
    _template = PageTemplate.blank();
    notifyListeners();
  }
}
