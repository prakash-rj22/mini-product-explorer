import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MiniProductExplorerApp());
}

class MiniProductExplorerApp extends StatelessWidget {
  const MiniProductExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Product Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const PlaceholderHomeScreen(),
    );
  }
}

class PlaceholderHomeScreen extends StatelessWidget {
  const PlaceholderHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Product Explorer'),
      ),
      body: const Center(
        child: Text('Mini Product Explorer — Setup Complete'),
      ),
    );
  }
}
