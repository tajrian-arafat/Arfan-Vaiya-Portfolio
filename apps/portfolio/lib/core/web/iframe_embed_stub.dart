import 'package:flutter/material.dart';

Widget buildIframeEmbed({required String url, required String viewType, double? aspectRatio}) {
  return AspectRatio(
    aspectRatio: aspectRatio ?? 16 / 9,
    child: Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_circle_outline, size: 48),
          SizedBox(height: 8),
          Text('Embed available on web'),
        ],
      ),
    ),
  );
}
