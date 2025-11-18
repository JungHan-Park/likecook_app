import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/routes/app_routes.dart';
import 'package:likecook_app/theme/colors.dart';
import 'package:likecook_app/theme/text_styles.dart';
import 'package:likecook_app/utils/format.dart';

/// 2열 그리드용 레시피 카드 (검색/카테고리 공용)
class RecipeListCard extends ConsumerWidget {
  final Recipe recipe;

  const RecipeListCard({super.key, required this.recipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.recipeDetail,
          arguments: {'id': recipe.id},
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: recipe.imageUrl == null
                  ? Container(
                      height: 100,
                      color: AppColors.primaryLight,
                      child: const Center(
                        child: Icon(
                          Icons.restaurant_menu,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : Image.network(
                      recipe.imageUrl!,
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            ),

            // 본문
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.category,
                    style: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recipe.mainIngredients.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySecondary,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        "${recipe.cookTimeMinutes}분",
                        style: AppTextStyles.bodySecondary,
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.bar_chart, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        recipe.difficulty,
                        style: AppTextStyles.bodySecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          ref
                              .read(recipeProvider.notifier)
                              .toggleLike(recipe.id);
                        },
                        child: Icon(
                          recipe.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: recipe.isLiked
                              ? Colors.redAccent
                              : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatCount(recipe.likes),
                        style: AppTextStyles.bodySecondary,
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
  }
}
