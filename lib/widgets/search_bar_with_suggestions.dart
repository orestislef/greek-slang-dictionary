import 'package:flutter/material.dart';

class SearchBarWithSuggestions extends StatefulWidget {
  final String query;
  final Future<List<String>> Function() loadSuggestions;
  final List<String> history;
  final Function(String) onSearch;
  final Function(String) onSuggestionTap;
  final VoidCallback onClearHistory;
  final Function(String) onRemoveFromHistory;

  const SearchBarWithSuggestions({
    super.key,
    required this.query,
    required this.loadSuggestions,
    required this.history,
    required this.onSearch,
    required this.onSuggestionTap,
    required this.onClearHistory,
    required this.onRemoveFromHistory,
  });

  @override
  State<SearchBarWithSuggestions> createState() => _SearchBarWithSuggestionsState();
}

class _SearchBarWithSuggestionsState extends State<SearchBarWithSuggestions> {
  bool _showSuggestions = false;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _controller = TextEditingController();
  List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _controller.text = widget.query;
    _focusNode.addListener(() async {
      setState(() {
        _showSuggestions = _focusNode.hasFocus;
      });
      if (_focusNode.hasFocus && widget.query.length >= 2) {
        _loadSuggestions();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    if (widget.query.length < 2) {
      setState(() => _suggestions = []);
      return;
    }
    final suggestions = await widget.loadSuggestions();
    if (mounted) {
      setState(() => _suggestions = suggestions);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SearchBar(
            focusNode: _focusNode,
            controller: _controller,
            shadowColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.5)),
            elevation: WidgetStateProperty.all(5.0),
            constraints: const BoxConstraints(
              minHeight: 40.0,
              maxHeight: 40.0,
            ),
            onTapOutside: (_) {
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() => _showSuggestions = false);
            },
            onSubmitted: (value) {
              widget.onSearch(value);
              setState(() => _showSuggestions = false);
            },
            onChanged: (value) {
              widget.onSearch(value);
              _loadSuggestions();
            },
            leading: const Icon(Icons.search),
            trailing: widget.query.isNotEmpty
                ? [
                    IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        _controller.clear();
                        widget.onSearch('');
                        _loadSuggestions();
                      },
                    ),
                  ]
                : null,
            hintText: 'Search slang terms...',
          ),
          if (_showSuggestions && (_suggestions.isNotEmpty || widget.history.isNotEmpty))
            Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_suggestions.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Text(
                        'SUGGESTIONS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                    ..._suggestions.map((suggestion) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.search, size: 20, color: Colors.grey),
                      title: Text(
                        suggestion,
                        style: const TextStyle(fontSize: 14),
                      ),
                      onTap: () {
                        _controller.text = suggestion;
                        widget.onSuggestionTap(suggestion);
                        setState(() => _showSuggestions = false);
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                    )),
                  ],
                  if (widget.history.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'RECENT SEARCHES',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onClearHistory,
                            child: const Text(
                              'Clear',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...widget.history.map((item) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.history, size: 20, color: Colors.grey),
                      title: Text(
                        item,
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                        onPressed: () => widget.onRemoveFromHistory(item),
                      ),
                      onTap: () {
                        _controller.text = item;
                        widget.onSuggestionTap(item);
                        setState(() => _showSuggestions = false);
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                    )),
                  ],
                ],
              ),
            ),
        ],
      );
  }
}
