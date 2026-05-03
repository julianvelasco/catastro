import 'package:flutter/material.dart';

class SoilBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color text;
  const SoilBadge(
      {Key? key,
      required this.label,
      required this.background,
      required this.text})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: TextStyle(color: text, fontSize: 12)),
    );
  }
}
