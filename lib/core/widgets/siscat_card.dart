import 'package:flutter/material.dart';

class SiscatCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final IconData? decorativeIcon;
  final VoidCallback? onTap;
  const SiscatCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.decorativeIcon,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Color(0xFFE6DED6))),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
