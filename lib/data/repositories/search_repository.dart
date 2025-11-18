import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/supabase/supabase_client.dart';

class SearchRepository {
  final _db = SupabaseManager.client;

  /// 🔍 다중 키워드 검색 + 제외 키워드 + 카테고리 필터 + 정렬
  Future<List<Recipe>> search({
    required List<String> includeKeywords,
    required List<String> excludeKeywords,
    String? category,
  }) async {
    try {
      // 1) 서버에서 전체 레시피 가져오기
      final List<dynamic> rows = await _db.from('recipes').select('*');

      final recipes = rows
          .map((row) => Recipe.fromMap(row as Map<String, dynamic>))
          .toList();

      // 2) 포함 키워드를 모두 포함한 레시피 우선순위 계산
      int matchScore(Recipe r) {
        int score = 0;

        for (final kw in includeKeywords) {
          final k = kw.toLowerCase();
          if (r.title.toLowerCase().contains(k)) score++;
          if (r.category.toLowerCase().contains(k)) score++;
          if (r.mainIngredients.any((ing) => ing.toLowerCase().contains(k))) {
            score++;
          }
        }

        return score;
      }

      // 3) 제외 키워드 필터링
      bool isExcluded(Recipe r) {
        for (final kw in excludeKeywords) {
          final k = kw.toLowerCase();

          if (r.title.toLowerCase().contains(k)) return true;
          if (r.category.toLowerCase().contains(k)) return true;
          if (r.mainIngredients.any((ing) => ing.toLowerCase().contains(k))) {
            return true;
          }
        }
        return false;
      }

      // 4) 카테고리 필터링
      List<Recipe> filtered = recipes.where((r) {
        if (category != null && category.trim().isNotEmpty) {
          if (r.category != category) return false;
        }
        if (isExcluded(r)) return false;
        return true;
      }).toList();

      // 5) 정렬 — 포함 키워드 많이 포함한 순 → 좋아요 순
      filtered.sort((a, b) {
        final scoreA = matchScore(a);
        final scoreB = matchScore(b);

        if (scoreA != scoreB) return scoreB.compareTo(scoreA);
        return b.likes.compareTo(a.likes);
      });

      return filtered;
    } catch (_) {
      return [];
    }
  }

  /// 🔥 추천 검색어 — 제목 + 재료 전체
  Future<List<String>> loadSuggestions() async {
    final List<dynamic> rows = await _db
        .from('recipes')
        .select('title, main_ingredients');

    final Set<String> suggestions = {};

    for (final row in rows) {
      suggestions.add(row['title']);

      final List<dynamic> ingredients = row['main_ingredients'];
      suggestions.addAll(ingredients.map((e) => e.toString()));
    }

    return suggestions.toList();
  }
}
