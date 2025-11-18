import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/data/repositories/recipe_repository.dart';
import 'package:likecook_app/models/recipe.dart';

/// 검색 Provider
final recipeSearchProvider =
    StateNotifierProvider<RecipeSearchNotifier, List<Recipe>>((ref) {
      final repo = ref.watch(recipeRepositoryProvider);
      return RecipeSearchNotifier(repo);
    });

/// Repository Provider
final recipeRepositoryProvider = Provider((ref) => RecipeRepository());

class RecipeSearchNotifier extends StateNotifier<List<Recipe>> {
  final RecipeRepository _repo;

  RecipeSearchNotifier(this._repo) : super([]);

  /// 🔍 서버 검색 실행 (include / exclude / 복수 카테고리)
  Future<void> search({
    required List<String> include,
    List<String> exclude = const [],
    List<String> categories = const [],
  }) async {
    try {
      final results = await _repo.searchRecipes(
        include: include,
        exclude: exclude,
        categories: categories,
      );
      state = results;
    } catch (e) {
      state = [];
    }
  }

  /// 🔍 추천 검색어
  Future<List<String>> suggestKeywords(String text) async {
    return _repo.suggestKeywords(text);
  }

  /// 초기화
  void clear() {
    state = [];
  }
}
