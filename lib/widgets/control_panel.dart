import 'package:flutter/material.dart';

class ControlPanel extends StatelessWidget {
  final bool isV2G;
  final double speed;
  final double alignment;
  final double soc;

  final Function(bool) onV2GChanged;
  final Function(double) onSpeedChanged;
  final Function(double) onAlignmentChanged;
  final Function(double) onSocChanged;

  const ControlPanel({
    super.key,
    required this.isV2G,
    required this.speed,
    required this.alignment,
    required this.soc,
    required this.onV2GChanged,
    required this.onSpeedChanged,
    required this.onAlignmentChanged,
    required this.onSocChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text("Enable V2G"),
            value: isV2G,
            onChanged: onV2GChanged,
          ),

          _slider("Speed", speed, onSpeedChanged),
          _slider("Alignment", alignment, onAlignmentChanged),
          _slider("Battery SoC", soc, onSocChanged),

          LinearProgressIndicator(value: soc / 100),
        ],
      ),
    );
  }

  Widget _slider(String title, double value, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Slider(value: value, max: 100, onChanged: onChanged),
      ],
    );
  }
}