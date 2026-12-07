import 'package:etc_meisai/userinterface/common/platform_style.dart';
import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// One choice of [AdaptiveSegmented].
class AdaptiveSegment<T> {
  const AdaptiveSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// A single-choice segmented control: a Liquid Glass control on iOS, and
/// Material's [SegmentedButton] on the other platforms.
class AdaptiveSegmented<T> extends StatelessWidget {
  const AdaptiveSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<AdaptiveSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (useIosStyle(context)) {
      return GlassSegmentedControl(
        segments: [for (final s in segments) GlassSegment(label: s.label)],
        selectedIndex: segments.indexWhere((s) => s.value == selected),
        onSegmentSelected: (i) => onChanged(segments[i].value),
      );
    }
    return SegmentedButton<T>(
      segments: [
        for (final s in segments)
          ButtonSegment(value: s.value, label: Text(s.label)),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }
}
