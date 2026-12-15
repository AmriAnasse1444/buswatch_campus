import 'package:flutter/material.dart';
import 'data/demo_seeder.dart';
import 'screens/home_screen.dart';
import 'screens/add_report_screen.dart';
import 'services/eta_calculator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DemoSeeder.seed();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BusWatch Campus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: HomeScreen(
        calculateEta: EtaCalculator.calculate,
        reportBuilder: (id) => AddReportScreen(initialLineId: id),
      ),
    );
  }
}
