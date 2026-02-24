import 'package:flutter/material.dart';
import 'package:lumina_book/core/widgets/staggered_fade_in_item.dart';

class LibraryGrid<T> extends StatelessWidget {
  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final double maxCrossAxisExtent;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final EdgeInsets padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const LibraryGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.maxCrossAxisExtent = 200,
    this.childAspectRatio = 0.65,
    this.crossAxisSpacing = 24,
    this.mainAxisSpacing = 32,
    this.padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: maxCrossAxisExtent,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return StaggeredFadeInItem(
          index: index,
          child: itemBuilder(context, items[index], index),
        );
      },
    );
  }
}
