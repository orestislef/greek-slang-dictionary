import 'package:flutter/material.dart';
import '../models/lemma.dart';
import '../services/storage_service.dart';
import '../widgets/lemma_card.dart';
import 'lemma_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Lemma> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await StorageService.loadFavorites();
    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite(Lemma lemma) async {
    final isFavorite = await StorageService.isFavorite(lemma);
    if (isFavorite) {
      await StorageService.removeFromFavorites(lemma);
    } else {
      await StorageService.addToFavorites(lemma);
    }
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _favorites.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No favorites yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap the heart icon on any lemma to save it',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: _favorites.length,
                    itemBuilder: (context, index) {
                      final lemma = _favorites[index];
                      return LemmaCard(
                        lemma: lemma,
                        isFavorite: true,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LemmaDetailScreen(
                                lemma: lemma,
                                isFavorite: true,
                                onFavoriteToggle: () => _toggleFavorite(lemma),
                              ),
                            ),
                          ).then((_) => _loadFavorites());
                        },
                        onFavoriteToggle: () => _toggleFavorite(lemma),
                      );
                    },
                  ),
      ),
    );
  }
}
