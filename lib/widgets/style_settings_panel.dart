import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/page_template.dart';

class StyleSettingsPanel extends StatelessWidget {
  const StyleSettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        final style = appState.style;
        final template = appState.template;

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                const Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const Divider(),

                // Font Selection
                const Text('Handwriting Font', style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButton<String>(
                  value: style.fontName,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Caveat', child: Text('Caveat')),
                    DropdownMenuItem(value: 'IndieFlower', child: Text('IndieFlower')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      appState.updateStyle(style.copyWith(fontName: val));
                    }
                  },
                ),
                const SizedBox(height: 10),

                // Font Size
                const Text('Font Size'),
                Slider(
                  value: style.fontSize,
                  min: 10,
                  max: 40,
                  onChanged: (val) => appState.updateStyle(style.copyWith(fontSize: val)),
                ),

                // Slant Angle
                const Text('Slant Angle'),
                Slider(
                  value: style.slantAngle,
                  min: -0.5,
                  max: 0.5,
                  onChanged: (val) => appState.updateStyle(style.copyWith(slantAngle: val)),
                ),

                // Spacing Density
                const Text('Spacing Density'),
                Slider(
                  value: style.spacingDensity,
                  min: 0.5,
                  max: 2.0,
                  onChanged: (val) => appState.updateStyle(style.copyWith(spacingDensity: val)),
                ),

                // Randomness Level
                const Text('Randomness (Humanization)'),
                Slider(
                  value: style.randomnessLevel,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (val) => appState.updateStyle(style.copyWith(randomnessLevel: val)),
                ),

                // Ink Density
                const Text('Ink Density / Opacity'),
                Slider(
                  value: style.inkDensity,
                  min: 0.2,
                  max: 1.0,
                  onChanged: (val) => appState.updateStyle(style.copyWith(inkDensity: val)),
                ),

                const Divider(),
                const Text('Page Template', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                DropdownButton<PageTemplateType>(
                  value: template.type,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: PageTemplateType.blank, child: Text('Blank Page')),
                    DropdownMenuItem(value: PageTemplateType.notebook, child: Text('Notebook')),
                    DropdownMenuItem(value: PageTemplateType.exam, child: Text('Exam Sheet')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      switch (val) {
                        case PageTemplateType.blank:
                          appState.updateTemplate(PageTemplate.blank());
                          break;
                        case PageTemplateType.notebook:
                          appState.updateTemplate(PageTemplate.notebook());
                          break;
                        case PageTemplateType.exam:
                          appState.updateTemplate(PageTemplate.exam());
                          break;
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
