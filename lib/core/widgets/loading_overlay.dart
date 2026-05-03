import 'package:flutter/material.dart';

class LoadingOverlay extends StatelessWidget {
  final bool loading;
  final Widget child;
  const LoadingOverlay({Key? key, required this.loading, required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (loading)
          Opacity(
            opacity: 0.6,
            child: ModalBarrier(dismissible: false, color: Colors.black87),
          ),
        if (loading) Center(child: CircularProgressIndicator()),
      ],
    );
  }
}
