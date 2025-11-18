import 'package:flutter/foundation.dart';

class Recipe {
  final String id;
  final String title;
  final String category;
  final String? imageUrl;
  final int cookTimeMinutes;
  final String difficulty;
  final List<String> mainIngredients;

  /// ✅ 새로 추가: 조리 순서
  /// Supabase 컬럼명: steps (text[])
  final List<String> steps;

  /// 좋아요 수
  final int likes;

  /// 사용자가 좋아요 눌렀는지
  final bool isLiked;

  /// 사용자가 북마크 했는지
  final bool isBookmarked;

  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    this.imageUrl,
    required this.cookTimeMinutes,
    required this.difficulty,
    required this.mainIngredients,
    this.steps = const [], // 기본값: 빈 리스트
    this.likes = 0,
    this.isLiked = false,
    this.isBookmarked = false,
  });

  /// 만약 로컬 JSON(assets)에서 불러올 일이 있다면 쓰는 팩토리
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      imageUrl: json['imageUrl'] as String?,
      cookTimeMinutes: json['cookTimeMinutes'] as int? ?? 0,
      difficulty: json['difficulty'] as String? ?? '보통',
      mainIngredients: (json['mainIngredients'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      steps: (json['steps'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      likes: json['likes'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
    );
  }

  /// ✅ Supabase용 팩토리
  /// 테이블: recipes
  /// 컬럼:
  ///   id (uuid)
  ///   title (text)
  ///   category (text)
  ///   image_url (text, nullable)
  ///   cook_time (int2 / int4)
  ///   difficulty (text)
  ///   main_ingredients (text[])
  ///   steps (text[])  ← 나중에 추가 예정
  ///   likes_count (int4)
  factory Recipe.fromMap(Map<String, dynamic> map) {
    final rawIngredients =
        (map['main_ingredients'] as List<dynamic>?) ?? const [];
    final rawSteps = (map['steps'] as List<dynamic>?) ?? const [];

    return Recipe(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      imageUrl: map['image_url'] as String?,
      cookTimeMinutes: (map['cook_time'] ?? 0) as int,
      difficulty: map['difficulty'] as String? ?? '보통',
      mainIngredients: rawIngredients
          .map((e) => e.toString())
          .toList(growable: false),
      steps: rawSteps.map((e) => e.toString()).toList(growable: false),
      likes: (map['likes_count'] ?? 0) as int,
      // 처음 로드할 땐 항상 false로 시작
      isLiked: false,
      isBookmarked: false,
    );
  }

  /// 상태 변경에 쓰는 copyWith
  Recipe copyWith({
    String? id,
    String? title,
    String? category,
    String? imageUrl,
    int? cookTimeMinutes,
    String? difficulty,
    List<String>? mainIngredients,
    List<String>? steps,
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
      steps: steps ?? this.steps,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
