// lib/widgets/responsive_grid.dart
import 'package:flutter/material.dart';

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        int columns = 1;
        final w = constraints.maxWidth;
        if (w >= 1200) {
          columns = 4;
        } else if (w >= 900)
          columns = 3;
        else if (w >= 600)
          columns = 2;
        else
          columns = 1;

        return GridView.count(
          crossAxisCount: columns,
          childAspectRatio: 1.3,
          padding: padding,
          children: children,
        );
      },
    );
  }
}
