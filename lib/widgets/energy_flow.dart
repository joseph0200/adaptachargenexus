import 'package:flutter/material.dart';

class EnergyFlow extends StatelessWidget {
  final double power;
  final bool isV2G;

  const EnergyFlow({super.key, required this.power, required this.isV2G});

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
          const Text("Energy Flow"),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const Icon(Icons.power, color: Colors.blue, size: 40),
              Icon(Icons.arrow_forward,
                  color: isV2G ? Colors.orange : Colors.greenAccent),
              const Icon(Icons.directions_car, size: 40),
            ],
          ),
          const SizedBox(height: 10),
          Text("${power.toStringAsFixed(2)} kW",
              style: const TextStyle(
                  fontSize: 26, color: Colors.greenAccent)),
        ],
      ),
    );
  }
}