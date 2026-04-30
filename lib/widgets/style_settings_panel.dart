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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      onPressed: () => appState.resetToDefault(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
                const Divider(),

                // Pen Style Group
                const Text('Pen Style', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                // Font Selection
                const Text('Handwriting Font', style: TextStyle(fontWeight: FontWeight.w500)),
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
                _buildSliderRow(
                  label: 'Font Size',
                  icon: Icons.format_size,
                  value: style.fontSize,
                  min: 10,
                  max: 40,
                  onChanged: (val) => appState.updateStyle(style.copyWith(fontSize: val)),
                ),

                // Slant Angle
                _buildSliderRow(
                  label: 'Slant Angle',
                  icon: Icons.text_rotation_angledown,
                  value: style.slantAngle,
                  min: -0.5,
                  max: 0.5,
                  onChanged: (val) => appState.updateStyle(style.copyWith(slantAngle: val)),
                ),

                // Spacing Density
                _buildSliderRow(
                  label: 'Spacing Density',
                  icon: Icons.format_line_spacing,
                  value: style.spacingDensity,
                  min: 0.5,
                  max: 2.0,
                  onChanged: (val) => appState.updateStyle(style.copyWith(spacingDensity: val)),
                ),

                // Randomness Level
                _buildSliderRow(
                  label: 'Randomness (Humanization)',
                  icon: Icons.shuffle,
                  value: style.randomnessLevel,
                  min: 0.0,
                  max: 1.0,
                  onChanged: (val) => appState.updateStyle(style.copyWith(randomnessLevel: val)),
                ),

                // Ink Density
                _buildSliderRow(
                  label: 'Ink Density / Opacity',
                  icon: Icons.opacity,
                  value: style.inkDensity,
                  min: 0.2,
                  max: 1.0,
                  onChanged: (val) => appState.updateStyle(style.copyWith(inkDensity: val)),
                ),

                const Divider(),
                // Page Layout Group
                const Text('Page Layout', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                const Text('Page Template', style: TextStyle(fontWeight: FontWeight.w500)),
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

  Widget _buildSliderRow({
    required String label,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[700]),
            const SizedBox(width: 8),
            Text(label),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
