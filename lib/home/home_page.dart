import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../services/supabase_service.dart';
import '../services/auth_service.dart';
import 'favorites_page.dart';
import 'package:share_plus/share_plus.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();

}

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver {
  final service = SupabaseService();
  final authService = AuthService();
  final searchController = TextEditingController();
  List<Quote> quotes = [];
  String? selectedCategory;
  bool loading = true;
  List<int> favoriteIds = [];
  Quote? quoteOfTheDay;


  final categories = [
    'motivation',
    'love',
    'success',
    'wisdom',
    'humor'
  ];

  void _showQuoteOfTheDayModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        Future.delayed(const Duration(seconds: 6), () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });

        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Quote of the Day",
                style: TextStyle(
                  color: Colors.amber,
                  letterSpacing: 1.2,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                quoteOfTheDay!.text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "- ${quoteOfTheDay!.author}",
                style: const TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadQuotes();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      loadQuotes();
    }
  }


  Future<void> loadQuotes() async {
    setState(() => loading = true);

    quotes = await service.fetchQuotes(category: selectedCategory);
    favoriteIds = await service.fetchFavoriteQuoteIds();

    if (quotes.isNotEmpty) {
      final today = DateTime.now();
      final daysSinceEpoch =
          today.difference(DateTime(1970, 1, 1)).inDays;

      quoteOfTheDay = quotes[daysSinceEpoch % quotes.length];
    }

    setState(() => loading = false);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F0F),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "QuoteVault",
          style: TextStyle(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, size: 20),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, size: 20),
            onPressed: () async {
              await authService.logout();
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (quoteOfTheDay != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16,20,16,12),
              child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showQuoteOfTheDayModal(),
              child: Card(
                color: const Color(0xFF222222),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Quote of the Day",
                        style: TextStyle(
                          letterSpacing: 1.2,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        quoteOfTheDay!.text,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "- ${quoteOfTheDay!.author}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search quotes...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) async {
                if (value.isEmpty) {
                  loadQuotes();
                } else {
                  setState(() => loading = true);
                  quotes = await service.searchQuotes(value);
                  setState(() => loading = false);
                }
              },
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ChoiceChip(
                    label: Text(
                      cat,
                      style: const TextStyle(fontSize: 14),
                    ),
                    selected: selectedCategory == cat,
                    selectedColor: Colors.amber.withOpacity(0.2),
                    backgroundColor: Colors.grey.shade800,
                    onSelected: (_) {
                      setState(() => selectedCategory = cat);
                      loadQuotes();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              itemCount: quotes.length,
              itemBuilder: (_, index) {
                final q = quotes[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                q.text,
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.6,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.share, size: 20),
                              onPressed: () {
                                Share.share('"${q.text}"\n\n— ${q.author}');
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                favoriteIds.contains(q.id)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              onPressed: () async {
                                if (favoriteIds.contains(q.id)) {
                                  await service.removeFavorite(q.id);
                                } else {
                                  await service.addFavorite(q.id);
                                }
                                loadQuotes();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            "— ${q.author}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
