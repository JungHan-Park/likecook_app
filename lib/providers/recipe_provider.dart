import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/data/recipe_loader.dart';

class RecipeNotifier extends StateNotifier<List<Recipe>> {
  RecipeNotifier() : super(const []) {
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final loaded = await loadRecipesFromJson();
    state = loaded;
  }

  // ❤️ 좋아요 토글
  void toggleLike(String id) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(
            isLiked: !r.isLiked,
            likes: r.isLiked ? r.likes - 1 : r.likes + 1,
          )
        else
          r,
    ];
  }

  // ⭐ 북마크 토글
  void toggleBookmark(String id) {
    state = [
      for (final r in state)
        if (r.id == id) r.copyWith(isBookmarked: !r.isBookmarked) else r,
    ];
  }

  // 특정 레시피 가져오기
  Recipe getById(String id) {
    return state.firstWhere((e) => e.id == id);
  }

  // 좋아요 순 인기 레시피
  List<Recipe> get popularRecipes {
    final sorted = [...state];
    sorted.sort((a, b) => b.likes.compareTo(a.likes));
    return sorted;
  }

  // 북마크된 레시피 목록
  List<Recipe> get bookmarkedRecipes {
    return state.where((e) => e.isBookmarked).toList();
  }
}

// 전역 Provider
final recipeProvider = StateNotifierProvider<RecipeNotifier, List<Recipe>>((
  ref,
) {
  return RecipeNotifier();
});
