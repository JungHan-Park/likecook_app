class Recipe {
  final String id;
  final String title;
  final String category;
  final String? imageUrl;
  final int cookTimeMinutes;
  final String difficulty;
  final List<String> mainIngredients;

  final int likes; // ❤️ 좋아요 수
  final bool isLiked; // 내가 좋아요 눌렀는지
  final bool isBookmarked; // 내가 북마크 했는지

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      imageUrl: json['imageUrl'] as String?,
      cookTimeMinutes: json['cookTimeMinutes'] as int,
      difficulty: json['difficulty'] as String,
      mainIngredients: (json['mainIngredients'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      likes: (json['likes'] ?? 0) as int,
      isLiked: (json['isLiked'] ?? false) as bool,
      isBookmarked: (json['isBookmarked'] ?? false) as bool,
    );
  }

  Recipe({
    required this.id,
    required this.title,
    required this.category,
    this.imageUrl,
    required this.cookTimeMinutes,
    required this.difficulty,
    required this.mainIngredients,
    this.likes = 0,
    this.isLiked = false,
    this.isBookmarked = false,
  });

  Recipe copyWith({
    String? id,
    String? title,
    String? category,
    String? imageUrl,
    int? cookTimeMinutes,
    String? difficulty,
    List<String>? mainIngredients,
    int? likes,
    bool? isLiked,
    bool? isBookmarked,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      difficulty: difficulty ?? this.difficulty,
      mainIngredients: mainIngredients ?? this.mainIngredients,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
