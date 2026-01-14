import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quote.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;
  SupabaseClient get client => _client;

  Future<List<Quote>> fetchQuotes({String? category}) async {
    final response = category == null
        ? await _client.from('quotes').select()
        : await _client
        .from('quotes')
        .select()
        .eq('category', category);

    return (response as List)
        .map((q) => Quote.fromMap(q))
        .toList();
  }
  Future<void> addFavorite(int quoteId) async {
    final userId = _client.auth.currentUser!.id;

    await _client.from('user_favorites').insert({
      'user_id': userId,
      'quote_id': quoteId,
    });
  }

  Future<void> removeFavorite(int quoteId) async {
    final userId = _client.auth.currentUser!.id;

    await _client
        .from('user_favorites')
        .delete()
        .eq('user_id', userId)
        .eq('quote_id', quoteId);
  }

  Future<List<int>> fetchFavoriteQuoteIds() async {
    final userId = _client.auth.currentUser!.id;

    final response = await _client
        .from('user_favorites')
        .select('quote_id')
        .eq('user_id', userId);

    return (response as List)
        .map((e) => e['quote_id'] as int)
        .toList();
  }

  Future<List<Quote>> searchQuotes(String query) async {
    final response = await _client
        .from('quotes')
        .select()
        .or(
      'text.ilike.%$query%,author.ilike.%$query%,category.ilike.%$query%',
    );

    return (response as List)
        .map((q) => Quote.fromMap(q))
        .toList();
  }

}
