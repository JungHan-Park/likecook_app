import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/routes/app_routes.dart';
import 'package:likecook_app/utils/format.dart';

class RecipeListScreen extends ConsumerWidget {
  final String category;

  const RecipeListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Recipe> recipes = ref.watch(recipeProvider);
    final filtered = recipes.where((r) => r.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: Text('$category 레시피')),
      body: filtered.isEmpty
          ? const Center(child: Text('레시피가 없습니다.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final recipe = filtered[i];
                return _RecipeCard(recipe: recipe);
              },
            ),
    );
  }
}

class _RecipeCard extends ConsumerWidget {
  final Recipe recipe;

  const _RecipeCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRoutes.recipeDetail,
            arguments: {'id': recipe.id},
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 이미지
            AspectRatio(
              aspectRatio: 16 / 9,
              child: recipe.imageUrl == null
                  ? Container(
                      color: color.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.restaurant_menu,
                        color: color.primary,
                        size: 40,
                      ),
                    )
                  : Image.network(recipe.imageUrl!, fit: BoxFit.cover),
            ),

            // 정보 + 버튼
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: theme.textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          recipe.category,
                          style: theme.textTheme.labelSmall!.copyWith(
                            color: color.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.cookTimeMinutes}분',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.bar_chart_rounded,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(recipe.difficulty, style: theme.textTheme.bodySmall),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    recipe.mainIngredients.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // ❤️ 좋아요 / ⭐ 북마크
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  // ❤️ 좋아요
                  GestureDetector(
                    onTap: () {
                      ref.read(recipeProvider.notifier).toggleLike(recipe.id);
                    },
                    child: Row(
                      children: [
                        Icon(
                          recipe.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: recipe.isLiked
                              ? Colors.redAccent
                              : Colors.grey,
                          size: 22,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formatCount(recipe.likes),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 20),

                  // ⭐ 북마크
                  GestureDetector(
                    onTap: () {
                      ref
                          .read(recipeProvider.notifier)
                          .toggleBookmark(recipe.id);
                    },
                    child: Icon(
                      recipe.isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: recipe.isBookmarked ? Colors.amber : Colors.grey,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
