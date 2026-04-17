import 'package:flutter/material.dart';
import 'widgets/ev_card.dart';
import 'widgets/energy_flow.dart';
import 'widgets/metric_card.dart';
import 'widgets/control_panel.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String selectedEV = "Tesla Model 3";
  String selectedCoil = "Circular";
  bool isV2G = false;

  double speed = 40;
  double alignment = 85;
  double soc = 78;

  final Map<String, String> evImages = {
    "Tesla Model 3": "assets/images/tesla.png",
    "Hyundai Kona": "assets/images/kona.png",
    "Tata Nexon": "assets/images/nexon.png",
  };

  double get coupling =>
      selectedCoil == "Circular" ? alignment * 0.85 : alignment * 0.95;

  double get efficiency => coupling * 0.9;

  double get power {
    double p = (efficiency / 100) * 12;
    return isV2G ? -p : p;
  }

  @override
  Widget build(BuildContext context) {

    double earnings = power < 0 ? (-power * 0.25) : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text("⚡ AdaptaCharge Nexus")),

      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0F1F), Color(0xFF111827)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Column(
          children: [

            /// 🚗 EV
            EVCard(
              selectedEV: selectedEV,
              imagePath: evImages[selectedEV]!,
            ),

            const SizedBox(height: 16),

            /// ⚡ FLOW
            EnergyFlow(
              power: power,
              isV2G: isV2G,
            ),

            const SizedBox(height: 16),

            /// 📊 METRICS
            Row(
              children: [
                MetricCard("Coupling", "${coupling.toStringAsFixed(1)}%"),
                MetricCard("Efficiency", "${efficiency.toStringAsFixed(1)}%"),
              ],
            ),

            const SizedBox(height: 16),

            /// 🎛 CONTROL
            ControlPanel(
              isV2G: isV2G,
              speed: speed,
              alignment: alignment,
              soc: soc,
              onV2GChanged: (v) => setState(() => isV2G = v),
              onSpeedChanged: (v) => setState(() => speed = v),
              onAlignmentChanged: (v) => setState(() => alignment = v),
              onSocChanged: (v) => setState(() => soc = v),
            ),

            const SizedBox(height: 16),

            /// 💰 GRID
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1F2937),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "Earnings: \$${earnings.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.greenAccent,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}