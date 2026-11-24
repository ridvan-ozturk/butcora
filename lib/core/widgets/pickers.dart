import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../constants/app_icons.dart';

/// Paletten renk seçimi.
class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key, required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final value in AppColors.palette)
          GestureDetector(
            onTap: () => onChanged(value),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Color(value),
              child: value == selected
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                  : null,
            ),
          ),
      ],
    );
  }
}

/// AppIcons içinden ikon seçimi.
class IconPicker extends StatelessWidget {
  const IconPicker({
    super.key,
    required this.selected,
    required this.color,
    required this.onChanged,
  });

  final String selected;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in AppIcons.all.entries)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onChanged(entry.key),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: entry.key == selected
                    ? color.withValues(alpha: 0.2)
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                border: entry.key == selected
                    ? Border.all(color: color, width: 2)
                    : null,
              ),
              child: Icon(
                entry.value,
                color: entry.key == selected ? color : scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
