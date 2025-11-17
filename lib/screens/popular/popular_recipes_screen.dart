import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/routes/app_routes.dart';
import 'package:likecook_app/utils/format.dart';

class PopularRecipesScreen extends ConsumerWidget {
  const PopularRecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipeProvider);
    final sorted = [...recipes]..sort((a, b) => b.likes.compareTo(a.likes));

    return Scaffold(
      appBar: AppBar(title: const Text('인기 레시피 전체보기')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sorted.length,
        itemBuilder: (_, i) {
          final recipe = sorted[i];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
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
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: recipe.imageUrl == null
                        ? Container(
                            color: Colors.green.withOpacity(0.1),
                            child: const Icon(Icons.restaurant_menu, size: 40),
                          )
                        : Image.network(recipe.imageUrl!, fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                ref
                                    .read(recipeProvider.notifier)
                                    .toggleLike(recipe.id);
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
                                  ),
                                  const SizedBox(width: 4),
                                  Text(formatCount(recipe.likes)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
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
                                color: recipe.isBookmarked
                                    ? Colors.amber
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
