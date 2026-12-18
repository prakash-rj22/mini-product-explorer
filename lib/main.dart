import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/api_service.dart';
import 'data/favorites_storage.dart';
import 'data/product_repository.dart';
import 'providers/product_provider.dart';
import 'ui/screens/product_list_screen.dart';

void main() {
  final repository = ProductRepository(
    apiService: ApiService(),
    favoritesStorage: FavoritesStorage(),
  );
  runApp(MiniProductExplorerApp(repository: repository));
}

/// Root widget for the Mini Product Explorer application.
class MiniProductExplorerApp extends StatelessWidget {
  /// Optional repository override used for dependency injection in tests.
  final ProductRepository? repository;

  const MiniProductExplorerApp({
    super.key,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final activeRepository = repository ??
        ProductRepository(
          apiService: ApiService(),
          favoritesStorage: FavoritesStorage(),
        );

    return ChangeNotifierProvider(
      create: (_) => ProductProvider(repository: activeRepository)..loadInitialData(),
      child: MaterialApp(
        title: 'Mini Product Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        home: const ProductListScreen(),
      ),
    );
  }
}
