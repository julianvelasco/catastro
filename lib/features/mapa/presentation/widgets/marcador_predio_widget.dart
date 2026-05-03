import 'package:flutter/material.dart';
import '../../../predio/domain/entities/predio.dart';

class MarcadorPredioWidget extends StatelessWidget {
  final Predio predio;
  final bool isSelected;
  final VoidCallback onTap;

  const MarcadorPredioWidget({
    super.key,
    required this.predio,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.location_on,
            color: isSelected ? Colors.red : Colors.blue,
            size: isSelected ? 40 : 30,
          ),
          if (isSelected)
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  predio.nombre,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
