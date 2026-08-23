// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

Widget buildIframeEmbed({required String url, required String viewType, double? aspectRatio}) {
  ui_web.platformViewRegistry.registerViewFactory(
    viewType,
    (int _) => html.IFrameElement()
      ..src = url
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..allowFullscreen = true,
  );

  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: AspectRatio(
      aspectRatio: aspectRatio ?? 16 / 9,
      child: HtmlElementView(viewType: viewType),
    ),
  );
}
