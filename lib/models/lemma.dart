class Lemma {
  final String title;
  final String definition;
  final String url;
  final DateTime? addedToFavorites;

  Lemma({
    required this.title,
    required this.definition,
    required this.url,
    this.addedToFavorites,
  });

  factory Lemma.fromJson(Map<String, dynamic> json) {
    return Lemma(
      title: json['title'] ?? '',
      definition: json['definition'] ?? '',
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'definition': definition,
      'url': url,
    };
  }

  Lemma copyWith({
    String? title,
    String? definition,
    String? url,
    DateTime? addedToFavorites,
  }) {
    return Lemma(
      title: title ?? this.title,
      definition: definition ?? this.definition,
      url: url ?? this.url,
      addedToFavorites: addedToFavorites ?? this.addedToFavorites,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lemma && other.title == title;
  }

  @override
  int get hashCode => title.hashCode;
}
