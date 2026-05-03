import 'package:flutter/material.dart';

class BarraBusquedaWidget extends StatelessWidget {
  final Function(String) onSearch;
  final VoidCallback onClear;
  final TextEditingController controller;

  const BarraBusquedaWidget({
    super.key,
    required this.onSearch,
    required this.onClear,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onSearch,
        decoration: InputDecoration(
          hintText: 'Buscar predio...',
          border: InputBorder.none,
          icon: const Icon(Icons.search),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.clear),
                )
              : null,
        ),
      ),
    );
  }
}
