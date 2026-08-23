import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

/// Scrolls so [context]'s widget sits just below a pinned top bar.
Future<void> scrollContextIntoView(
  BuildContext context,
  ScrollController controller, {
  double pinnedHeaderHeight = 88,
  Duration duration = const Duration(milliseconds: 650),
  Curve curve = Curves.easeInOutCubic,
}) async {
  if (!controller.hasClients) return;
  final renderObject = context.findRenderObject();
  if (renderObject == null) return;

  final viewport = RenderAbstractViewport.of(renderObject);
  final revealed = viewport.getOffsetToReveal(renderObject, 0.0);
  final target = (revealed.offset - pinnedHeaderHeight).clamp(
    0.0,
    controller.position.maxScrollExtent,
  );

  await controller.animateTo(target, duration: duration, curve: curve);
}
