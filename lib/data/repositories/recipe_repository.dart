import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/supabase/supabase_client.dart';

class RecipeRepository {
  final _db = SupabaseManager.client;

  /// 🔵 모든 레시피 불러오기 (likes_count 내림차순)
  Future<List<Recipe>> fetchAllRecipes() async {
    final List<dynamic> response = await _db
        .from('recipes')
        .select('*')
        .order('likes_count', ascending: false);

    return response.map((row) => Recipe.fromMap(row)).toList();
  }

  /// 🔵 좋아요 수 업데이트 (likes_count 컬럼 업데이트)
  Future<void> updateLikes(String id, int likes) async {
    await _db.from('recipes').update({'likes_count': likes}).eq('id', id);
  }

  // ==========================================================
  //  🔍 고급 검색 기능 (여러 include / exclude / 카테고리 복수 선택)
  // ==========================================================

  Future<List<Recipe>> searchRecipes({
    required List<String> include,
    List<String> exclude = const [],
    List<String> categories = const [],
  }) async {
    try {
      /// 1) 모든 레시피 가져오기
      final List<dynamic> rows = await _db.from('recipes').select('*');

      List<Recipe> all = rows.map((map) => Recipe.fromMap(map)).toList();
      List<Recipe> filtered = List.from(all);

      /// 2) include 필터 적용 (키워드 1개 이상 포함)
      if (include.isNotEmpty) {
        filtered = filtered.where((recipe) {
          final ingredients = recipe.mainIngredients
              .map((e) => e.toLowerCase())
              .toList();
          final title = recipe.title.toLowerCase();

          int matchCount = 0;

          for (final kw in include) {
            final k = kw.toLowerCase();
            if (title.contains(k) ||
                ingredients.any((ing) => ing.contains(k))) {
              matchCount++;
            }
          }

          return matchCount > 0;
        }).toList();

        // 정렬: 더 많은 키워드를 포함한 레시피가 위로
        filtered.sort((a, b) {
          int countA = _countMatches(a, include);
          int countB = _countMatches(b, include);
          return countB.compareTo(countA);
        });
      }

      /// 3) exclude 필터 적용
      if (exclude.isNotEmpty) {
        filtered = filtered.where((recipe) {
          final ingredients = recipe.mainIngredients
              .map((e) => e.toLowerCase())
              .toList();
          final title = recipe.title.toLowerCase();

          for (final kw in exclude) {
            final k = kw.toLowerCase();
            if (title.contains(k) ||
                ingredients.any((ing) => ing.contains(k))) {
              return false;
            }
          }
          return true;
        }).toList();
      }

      /// 4) 카테고리 복수 선택 필터 적용
      if (categories.isNotEmpty) {
        filtered = filtered
            .where((r) => categories.contains(r.category))
            .toList();
      }

      return filtered;
    } catch (e) {
      // TODO: 필요하면 에러 로깅
      print("검색 오류: $e");
      return [];
    }
  }

  int _countMatches(Recipe recipe, List<String> include) {
    final ingredients = recipe.mainIngredients
        .map((e) => e.toLowerCase())
        .toList();
    final title = recipe.title.toLowerCase();

    int count = 0;
    for (final kw in include) {
      final k = kw.toLowerCase();
      if (title.contains(k) || ingredients.any((ing) => ing.contains(k))) {
        count++;
      }
    }
    return count;
  }

  // ==========================================================
  //  🔵 추천 검색어 기능 (제목 + 재료 기반)
  // ==========================================================

  Future<List<String>> suggestKeywords(String text) async {
    if (text.trim().isEmpty) return [];

    final q = text.toLowerCase();

    final List<dynamic> rows = await _db
        .from('recipes')
        .select('title, main_ingredients');

    final Set<String> set = {};

    for (final row in rows) {
      final title = (row['title'] as String).toLowerCase();
      final ingredients = (row['main_ingredients'] as List)
          .map((e) => e.toString())
          .toList();

      if (title.contains(q)) set.add(title);

      for (final ing in ingredients) {
        if (ing.toLowerCase().contains(q)) {
          set.add(ing);
        }
      }
    }

    return set.take(12).toList(); // 최대 12개 추천
  }
}
