import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/lemma.dart';
import '../services/lemma_service.dart';
import '../services/storage_service.dart';
import '../widgets/search_bar_with_suggestions.dart';
import '../widgets/lemma_card.dart';
import '../widgets/skeleton_loading.dart';
import 'lemma_detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // MEMORY EFFICIENT: Only store currently visible items
  List<Lemma> _visibleLemmas = [];
  List<String> _searchHistory = [];
  String _query = '';
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  // Pagination
  static const int _itemsPerPage = 20;
  int _currentPage = 0;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initialize();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Initialize database
      await LemmaService.initialize();

      // Load first page
      await _loadPage(0);

      // Load history
      final history = await StorageService.loadSearchHistory();

      setState(() {
        _searchHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPage(int page) async {
    final offset = page * _itemsPerPage;

    final lemmas = await LemmaService.getLemmasPaginated(
      offset: offset,
      limit: _itemsPerPage,
      searchQuery: _query.isEmpty ? null : _query,
    );

    final total = await LemmaService.getLemmasCount(
      searchQuery: _query.isEmpty ? null : _query,
    );

    setState(() {
      if (page == 0) {
        _visibleLemmas = lemmas;
      } else {
        _visibleLemmas.addAll(lemmas);
      }
      _currentPage = page;
      _hasMore = _visibleLemmas.length < total;
      _isLoadingMore = false;
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() => _isLoadingMore = true);
    await _loadPage(_currentPage + 1);
  }

  Future<void> _updateSearch(String value) async {
    setState(() {
      _query = value;
      _isLoading = true;
      _visibleLemmas = [];
      _currentPage = 0;
      _hasMore = true;
    });

    await _loadPage(0);

    setState(() => _isLoading = false);
  }

  Future<void> _onSearchSubmit(String value) async {
    await StorageService.addToHistory(value);
    final history = await StorageService.loadSearchHistory();
    setState(() => _searchHistory = history);
  }

  Future<void> _toggleFavorite(Lemma lemma) async {
    final isFavorite = await StorageService.isFavorite(lemma);
    if (isFavorite) {
      await StorageService.removeFromFavorites(lemma);
    } else {
      await StorageService.addToFavorites(lemma);
    }
    setState(() {}); // Refresh UI
  }

  Future<bool> _isFavorite(Lemma lemma) async {
    return await StorageService.isFavorite(lemma);
  }

  Future<void> _clearHistory() async {
    await StorageService.clearHistory();
    setState(() => _searchHistory = []);
  }

  Future<void> _removeFromHistory(String query) async {
    await StorageService.removeFromHistory(query);
    final history = await StorageService.loadSearchHistory();
    setState(() => _searchHistory = history);
  }

  Future<List<String>> _getSuggestions() async {
    return await LemmaService.getSearchSuggestions(_query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Blur layer that blurs content behind
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.purple.withValues(alpha: 0.85),
                    Colors.purple.withValues(alpha: 0.6),
                    Colors.purple.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.4, 0.75, 1.0],
                ),
              ),
            ),
            // AppBar content
            Positioned.fill(
              top: MediaQuery.of(context).padding.top,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        alignment: Alignment.center,
                        child: SearchBarWithSuggestions(
                          query: _query,
                          loadSuggestions: _getSuggestions,
                          history: _searchHistory,
                          onSearch: _updateSearch,
                          onSuggestionTap: (value) {
                            _updateSearch(value);
                            _onSearchSubmit(value);
                          },
                          onClearHistory: _clearHistory,
                          onRemoveFromHistory: _removeFromHistory,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const FavoritesScreen()),
                        ).then((_) => setState(() {}));
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.lightBlueAccent, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _error != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error: $_error',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _initialize,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : _isLoading && _visibleLemmas.isEmpty
                ? SkeletonList(
                    itemCount: 8,
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 80.0,
                      bottom: MediaQuery.of(context).padding.bottom + 16,
                    ),
                  )
                : _visibleLemmas.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Nothing found',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        itemCount:
                            _visibleLemmas.length + (_isLoadingMore ? 1 : 0),
                        padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 80.0,
                          bottom: MediaQuery.of(context).padding.bottom + 16,
                        ),
                        itemBuilder: (context, index) {
                          if (index == _visibleLemmas.length) {
                            return const SkeletonCard();
                          }

                          final lemma = _visibleLemmas[index];
                          return FutureBuilder<bool>(
                            future: _isFavorite(lemma),
                            builder: (context, snapshot) {
                              final isFav = snapshot.data ?? false;
                              return LemmaCard(
                                lemma: lemma,
                                isFavorite: isFav,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => LemmaDetailScreen(
                                        lemma: lemma,
                                        isFavorite: isFav,
                                        onFavoriteToggle: () =>
                                            _toggleFavorite(lemma),
                                      ),
                                    ),
                                  ).then((_) => setState(() {}));
                                },
                                onFavoriteToggle: () => _toggleFavorite(lemma),
                              );
                            },
                          );
                        },
                      ),
      ),
    );
  }
}
