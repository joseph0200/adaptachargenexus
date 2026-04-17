import 'package:flutter/material.dart';

class EVCard extends StatelessWidget {
  final String selectedEV;
  final String imagePath;

  const EVCard({super.key, required this.selectedEV, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(selectedEV, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 10),
          Image.asset(imagePath, height: 120),
        ],
      ),
    );
  }
}