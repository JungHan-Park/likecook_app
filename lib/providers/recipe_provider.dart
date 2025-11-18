import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/data/repositories/recipe_repository.dart';
import 'package:likecook_app/models/recipe.dart';

/// Repository Provider
final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepository();
});

/// 레시피 전체 상태 Provider
final recipeProvider = StateNotifierProvider<RecipeNotifier, List<Recipe>>((
  ref,
) {
  final repo = ref.watch(recipeRepositoryProvider);
  return RecipeNotifier(repo)..loadRecipes();
});

class RecipeNotifier extends StateNotifier<List<Recipe>> {
  final RecipeRepository _repo;

  RecipeNotifier(this._repo) : super(const []);

  /// 🔵 Supabase에서 전체 레시피 불러오기
  Future<void> loadRecipes() async {
    try {
      final recipes = await _repo.fetchAllRecipes();
      state = recipes;
    } catch (e) {
      print(">>> [loadRecipes] ERROR: $e");
    }
  }

  /// 🔴 좋아요 토글
  Future<void> toggleLike(String id) async {
    final index = state.indexWhere((r) => r.id == id);
    if (index == -1) return;

    final old = state[index];
    final newIsLiked = !old.isLiked;
    final newLikes = old.likes + (newIsLiked ? 1 : -1);

    // 1) 로컬 상태 즉시 업데이트 (Optimistic UI)
    final updated = old.copyWith(isLiked: newIsLiked, likes: newLikes);

    state = [...state.sublist(0, index), updated, ...state.sublist(index + 1)];

    // 2) 서버 likes_count 값 업데이트
    try {
      await _repo.updateLikes(id, newLikes);
    } catch (e) {
      print(">>> [toggleLike] ERROR: $e");
    }
  }

  /// ⭐ 북마크 토글 (로컬에서만 유지)
  void toggleBookmark(String id) {
    state = [
      for (final r in state)
        if (r.id == id) r.copyWith(isBookmarked: !r.isBookmarked) else r,
    ];
  }

  /// 특정 레시피 가져오기
  Recipe getById(String id) {
    return state.firstWhere((e) => e.id == id);
  }

  /// 좋아요 순 인기 레시피
  List<Recipe> get popularRecipes {
    final sorted = [...state];
    sorted.sort((a, b) => b.likes.compareTo(a.likes));
    return sorted;
  }

  /// 북마크한 레시피들
  List<Recipe> get bookmarkedRecipes {
    return state.where((e) => e.isBookmarked).toList();
  }
}
