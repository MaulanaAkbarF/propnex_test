// import 'package:flutter/material.dart';
// import 'package:flutter_layout_grid/flutter_layout_grid.dart';
// import '../../../../../core/constant_values/constant_int_and_double.dart';
// import '../../../styleconfig/themecolors.dart';
//
// class UniformHeightGrid extends StatefulWidget {
//   final int itemCount;
//   final Widget Function(BuildContext context, int index) itemBuilder;
//   final void Function(int index) onTap;
//
//   const UniformHeightGrid({
//     super.key,
//     required this.itemCount,
//     required this.itemBuilder,
//     required this.onTap,
//   });
//
//   @override
//   State<UniformHeightGrid> createState() => UniformHeightGridState();
// }
//
// class UniformHeightGridState extends State<UniformHeightGrid> {
//   List<GlobalKey> _keys = [];
//   double? _uniformHeight;
//
//   @override
//   void initState() {
//     super.initState();
//     _resetKeys();
//     WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndUpdate());
//   }
//
//   @override
//   void didUpdateWidget(UniformHeightGrid oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.itemCount != widget.itemCount) {
//       setState(() => _uniformHeight = null);
//       _resetKeys();
//       WidgetsBinding.instance.addPostFrameCallback((_) => _measureAndUpdate());
//     }
//   }
//
//   void _resetKeys() {
//     _keys = List.generate(widget.itemCount, (_) => GlobalKey());
//   }
//
//   void _measureAndUpdate() {
//     if (!mounted) return;
//     double maxH = 0.0;
//     for (final key in _keys) {
//       final ctx = key.currentContext;
//       if (ctx == null) continue;
//       final box = ctx.findRenderObject() as RenderBox?;
//       if (box == null) continue;
//       final h = box.size.height;
//       if (h > maxH) maxH = h;
//     }
//     if (maxH > 0.0 && mounted) {
//       setState(() => _uniformHeight = maxH);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isMeasured = _uniformHeight != null;
//     final int rowCount = (widget.itemCount / 2).ceil();
//
//     final Widget grid = LayoutGrid(
//       columnSizes: [1.fr, 1.fr],
//       rowSizes: List<TrackSize>.generate(rowCount, (_) => auto),
//       columnGap: 5,
//       rowGap: 5,
//       children: List.generate(widget.itemCount, (index) {
//         final Widget item = GestureDetector(
//           onTap: () => widget.onTap(index),
//           child: Container(
//             key: _keys[index],
//             padding: EdgeInsets.all(paddingMid),
//             decoration: BoxDecoration(
//               color: ThemeColors.primaryLowFillTransparent(context),
//               borderRadius: BorderRadius.circular(radiusTriangle),
//             ),
//             child: widget.itemBuilder(context, index),
//           ),
//         );
//
//         if (isMeasured) return SizedBox(height: _uniformHeight, child: item);
//         return item;
//       }),
//     );
//
//     if (!isMeasured) {
//       return SingleChildScrollView(
//         physics: const NeverScrollableScrollPhysics(),
//         child: Opacity(opacity: 0.0, child: grid),
//       );
//     }
//
//     return SingleChildScrollView(child: grid);
//   }
// }