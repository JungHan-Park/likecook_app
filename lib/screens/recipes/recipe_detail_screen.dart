import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/theme/colors.dart';
import 'package:likecook_app/theme/text_styles.dart';
import 'package:likecook_app/utils/format.dart';

class RecipeDetailScreen extends ConsumerWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipeProvider);
    final recipe = recipes.firstWhere((r) => r.id == recipeId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: AppColors.primary,
            actions: [
              // ❤️ 좋아요 + 숫자
              GestureDetector(
                onTap: () {
                  ref.read(recipeProvider.notifier).toggleLike(recipe.id);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      recipe.isLiked ? Icons.favorite : Icons.favorite_border,
                      color: recipe.isLiked ? Colors.redAccent : Colors.white,
                      size: 26,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatCount(recipe.likes),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // ⭐ 북마크
              IconButton(
                icon: Icon(
                  recipe.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: recipe.isBookmarked ? Colors.amber : Colors.white,
                ),
                onPressed: () {
                  ref.read(recipeProvider.notifier).toggleBookmark(recipe.id);
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              background: recipe.imageUrl == null
                  ? Container(
                      color: AppColors.primaryLight,
                      child: const Icon(
                        Icons.restaurant_menu,
                        size: 80,
                        color: AppColors.primary,
                      ),
                    )
                  : Image.network(recipe.imageUrl!, fit: BoxFit.cover),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 카테고리 / 시간 / 난이도
                  Row(
                    children: [
                      _buildTag(recipe.category),
                      const SizedBox(width: 8),
                      _buildIconText(
                        Icons.schedule,
                        "${recipe.cookTimeMinutes}분",
                      ),
                      const SizedBox(width: 8),
                      _buildIconText(Icons.bar_chart, recipe.difficulty),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Text("필요한 재료", style: AppTextStyles.title),
                  const SizedBox(height: 12),
                  ...recipe.mainIngredients.map(
                    (ing) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 8,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(ing, style: AppTextStyles.body),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Text("조리 순서", style: AppTextStyles.title),
                  const SizedBox(height: 12),
                  _buildStep("1. 모든 재료를 준비해주세요."),
                  _buildStep("2. 필요한 재료를 손질합니다."),
                  _buildStep("3. 팬을 달궈 조리합니다."),
                  _buildStep("4. 맛을 보고 완성합니다."),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildIconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryDark),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.bodySecondary),
      ],
    );
  }

  Widget _buildStep(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("●  "),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}
