import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../services/supabase_service.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final service = SupabaseService();
  List<Quote> favorites = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    setState(() => loading = true);

    final favoriteIds = await service.fetchFavoriteQuoteIds();

    if (favoriteIds.isEmpty) {
      favorites = [];
    } else {
      final response = await service.client
          .from('quotes')
          .select()
          .inFilter('id', favoriteIds);

      favorites = (response as List)
          .map((q) => Quote.fromMap(q))
          .toList();
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favorites")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
          ? const Center(child: Text("No favorites yet"))
          : ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (_, i) {
          final q = favorites[i];
          return ListTile(
            title: Text(q.text),
            subtitle: Text(q.author),
          );
        },
      ),
    );
  }
}
