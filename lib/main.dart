import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => DashboardService(),
      child: const MyApp(),
    ),
  );
}

/// ================= THEME COLORS =================
const Color bgColor = Color(0xFF121622);
const Color cardColor = Color(0xFF1E2333);
const Color accentColor = Color(0xFF33DE96);
const Color navColor = Color(0xFF181C2A);
const Color expenseColor = Color(0xFFFFB74D);

enum SystemState { idle, charging, discharging }

/// ================= MODELS =================
class SessionLog {
  final String title;
  final String date;
  final double kwh;
  final double amount;
  final bool isEarning;

  SessionLog(this.title, this.date, this.kwh, this.amount, this.isEarning);
}

/// ================= SERVICE =================
class DashboardService extends ChangeNotifier {
  SystemState state = SystemState.idle;

  double power = 0;
  double soc = 78;
  
  // Real-world Indian pricing simulation
  double earnings = 125.50; 
  double sellPrice = 5.00; // ₹5.00 per kWh
  double minSoC = 40.0;

  String selectedEV = "tesla";
  String coil = "circular";
  bool v2g = true;

  // History Tracking
  List<SessionLog> historyLogs = [
    SessionLog("V2G Export", "15 Apr 2026, 2:30 PM", 10.5, 52.50, true),
    SessionLog("Smart Charge", "14 Apr 2026, 10:00 PM", 18.0, 144.00, false),
    SessionLog("V2G Export", "13 Apr 2026, 5:15 PM", 8.0, 40.00, true),
  ];

  // Active session variables
  double sessionChargeKwh = 0;
  double sessionChargeCost = 0;
  double sessionDischargeKwh = 0;
  double sessionDischargeEarned = 0;

  Timer? timer;

  DashboardService() {
    _simulate();
  }

  void changeEV(String ev) {
    selectedEV = ev;
    notifyListeners();
  }

  void changeCoil(String c) {
    coil = c;
    notifyListeners();
  }

  void toggleV2G(bool v) {
    v2g = v;
    notifyListeners();
  }

  void updateSellPrice(double price) {
    sellPrice = price;
    notifyListeners();
  }

  void updateMinSoC(double value) {
    minSoC = value;
    notifyListeners();
  }

  void startStop() {
    if (state == SystemState.idle) {
      state = SystemState.charging;
      power = 7.4; // Realistic AC home charging kW
      sessionChargeKwh = 0;
      sessionChargeCost = 0;
      sessionDischargeKwh = 0;
      sessionDischargeEarned = 0;
    } else {
      // Create History Log when stopped
      if (sessionChargeKwh > 0) {
        historyLogs.insert(0, SessionLog(
          "Smart Charge", "Just Now", sessionChargeKwh, sessionChargeCost, false
        ));
      }
      if (sessionDischargeKwh > 0) {
        historyLogs.insert(0, SessionLog(
          "V2G Export", "Just Now", sessionDischargeKwh, sessionDischargeEarned, true
        ));
      }
      
      state = SystemState.idle;
      power = 0;
    }
    notifyListeners();
  }

  void _simulate() {
    final r = Random();
    timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (state == SystemState.idle) return;

      // Fluctuate states based on GridSmart logic
      if (v2g && soc > minSoC && r.nextDouble() > 0.7) {
        state = SystemState.discharging;
        power = -5.0; // Sending 5kW to grid
      } else if (soc < 100 && r.nextDouble() > 0.7) {
        state = SystemState.charging;
        power = 7.4; // Taking 7.4kW from grid
      }

      // Add dummy data metrics for visual simulation
      if (state == SystemState.charging) {
        soc += 0.2;
        if (soc > 100) soc = 100;
        sessionChargeKwh += 0.2;
        sessionChargeCost += (0.2 * 8.0); // Costing avg ₹8.0 per kWh
      } else if (state == SystemState.discharging) {
        soc -= 0.2;
        sessionDischargeKwh += 0.2;
        double earned = 0.2 * sellPrice;
        earnings += earned;
        sessionDischargeEarned += earned;
      }

      notifyListeners();
    });
  }
}

/// ================= APP =================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AdaptaCharge Nexus',
      theme: ThemeData(
        scaffoldBackgroundColor: bgColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: bgColor,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: const Home(),
    );
  }
}

/// ================= NAV =================
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int index = 0; 

  final screens = const [
    Dashboard(),
    GridSmart(),
    History(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AdaptaCharge Nexus")),
      body: screens[index],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: navColor,
        selectedItemColor: accentColor,
        unselectedItemColor: Colors.white54,
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_customize), label: "Dashboard"),
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_on), label: "GridSmart"),
          BottomNavigationBarItem(
              icon: Icon(Icons.history), label: "History"),
        ],
      ),
    );
  }
}

/// ================= DASHBOARD =================
class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardService>(
      builder: (context, s, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// 🚗 EV SELECTOR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _evCard(s, "tesla", "assets/images/tesla.png", Icons.directions_car),
                  _evCard(s, "kona", "assets/images/kona.png", Icons.directions_car_filled),
                  _evCard(s, "nexon", "assets/images/nexon.png", Icons.electric_car),
                ],
              ),
              const SizedBox(height: 20),

              /// 🔄 COIL SELECTOR
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _coilCard(s, "circular", "assets/images/coil_circular.png", Icons.adjust),
                  const SizedBox(width: 20),
                  _coilCard(s, "dd", "assets/images/coil_dd.png", Icons.all_inclusive),
                ],
              ),
              const SizedBox(height: 30),

              /// ⚡ POWER (GLOW)
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: s.power.abs()),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, _) {
                  return Column(
                    children: [
                      Icon(
                        s.state == SystemState.discharging
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 50,
                        color: s.state == SystemState.discharging
                            ? Colors.redAccent
                            : accentColor,
                      ),
                      Text(
                        "${s.power.toStringAsFixed(1)} kW",
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: s.state == SystemState.discharging
                              ? Colors.redAccent
                              : accentColor,
                          shadows: [
                            Shadow(
                              blurRadius: 25,
                              color: s.state == SystemState.discharging
                                  ? Colors.redAccent
                                  : accentColor,
                            )
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              /// 🔋 SOC
              LinearProgressIndicator(
                value: s.soc / 100,
                backgroundColor: cardColor,
                color: accentColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text("${s.soc.toStringAsFixed(1)}%",
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 30),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cardColor,
                  foregroundColor: accentColor,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: s.startStop,
                child: Text(
                  s.state == SystemState.idle ? "Start Charging" : "Stop Session",
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _evCard(DashboardService s, String name, String img, IconData fallback) {
    bool selected = s.selectedEV == name;
    return GestureDetector(
      onTap: () => s.changeEV(name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          border: Border.all(
              color: selected ? accentColor : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(fallback, size: 40, color: selected ? accentColor : Colors.white70),
            const SizedBox(height: 8),
            Text(name.toUpperCase(), style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _coilCard(DashboardService s, String name, String img, IconData fallback) {
    bool selected = s.coil == name;
    return GestureDetector(
      onTap: () => s.changeCoil(name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          border: Border.all(
              color: selected ? accentColor : Colors.transparent, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(fallback, size: 40, color: selected ? accentColor : Colors.white70),
      ),
    );
  }
}

/// ================= GRID SMART =================
class GridSmart extends StatelessWidget {
  const GridSmart({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardService>(
      builder: (context, s, _) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            /// ENABLE V2G TOGGLE CARD
            _buildCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.auto_graph, color: accentColor, size: 20),
                      SizedBox(width: 12),
                      Text("Enable GridSmart V2G",
                          style: TextStyle(fontSize: 16, color: Colors.white)),
                    ],
                  ),
                  Switch(
                    value: s.v2g,
                    onChanged: s.toggleV2G,
                    activeColor: Colors.black,
                    activeTrackColor: accentColor,
                    inactiveThumbColor: Colors.grey,
                    inactiveTrackColor: bgColor,
                  ),
                ],
              ),
            ),

            /// SELL PRICE SLIDER CARD (IN RUPEES)
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Sell to Grid Above Price",
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCustomSlider(
                          value: s.sellPrice,
                          min: 2.0,
                          max: 12.0,
                          divisions: 20, // allows 0.5 step increments
                          onChanged: s.updateSellPrice,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "₹${s.sellPrice.toStringAsFixed(2)} / kWh",
                        style: const TextStyle(fontSize: 15, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// MINIMUM SOC SLIDER CARD
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Never Discharge Below SoC",
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCustomSlider(
                          value: s.minSoC,
                          min: 20,
                          max: 80,
                          divisions: 6,
                          onChanged: s.updateMinSoC,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "${s.minSoC.toInt()} %",
                        style: const TextStyle(fontSize: 15, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// EARNINGS FOOTER CARD
            _buildCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.currency_rupee, color: accentColor, size: 20),
                      SizedBox(width: 12),
                      Text("Total V2G Earnings",
                          style: TextStyle(fontSize: 16, color: Colors.white)),
                    ],
                  ),
                  Text(
                    "₹${s.earnings.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 18, color: accentColor, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: child,
    );
  }

  Widget _buildCustomSlider({
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: accentColor,
        inactiveTrackColor: bgColor,
        thumbColor: accentColor,
        overlayColor: accentColor.withOpacity(0.2),
        trackHeight: 4,
        tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2),
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.white24,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    );
  }
}

/// ================= HISTORY =================
class History extends StatelessWidget {
  const History({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardService>(
      builder: (context, s, _) {
        if (s.historyLogs.isEmpty) {
          return const Center(
            child: Text("No charging history yet", style: TextStyle(color: Colors.white54)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: s.historyLogs.length,
          itemBuilder: (context, index) {
            final log = s.historyLogs[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: log.isEarning
                              ? accentColor.withOpacity(0.15)
                              : expenseColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          log.isEarning ? Icons.electric_bolt : Icons.ev_station,
                          color: log.isEarning ? accentColor : expenseColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(log.date,
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${log.isEarning ? '+' : '-'}₹${log.amount.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: log.isEarning ? accentColor : expenseColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text("${log.kwh.toStringAsFixed(1)} kWh",
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}