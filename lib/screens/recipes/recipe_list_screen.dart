import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/routes/app_routes.dart';
import 'package:likecook_app/theme/colors.dart';
import 'package:likecook_app/theme/text_styles.dart';
import 'package:shimmer/shimmer.dart';

class RecipeListScreen extends ConsumerWidget {
  final String category;

  const RecipeListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipeProvider);

    // 카테고리 필터
    final filtered = recipes.where((e) => e.category == category).toList();

    // 아주 단순하게: 레시피 목록이 비어 있으면 로딩중이라고 가정
    final bool isLoading = recipes.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$category 레시피",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: isLoading
            ? _buildShimmerGrid() // 🔥 스켈레톤 + Shimmer
            : filtered.isEmpty
            ? const Center(
                child: Text(
                  "레시피가 없습니다.",
                  style: TextStyle(color: Colors.black54, fontSize: 16),
                ),
              )
            : GridView.builder(
                itemCount: filtered.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (_, i) => _RecipeCard(recipe: filtered[i]),
              ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // ⭐ Shimmer Skeleton Grid
  // ─────────────────────────────────────────────
  Widget _buildShimmerGrid() {
    return GridView.builder(
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (_, __) => const _ShimmerCard(),
    );
  }
}

// ─────────────────────────────────────────────
// ⭐ 실제 레시피 카드 UI
// ─────────────────────────────────────────────
class _RecipeCard extends ConsumerWidget {
  final Recipe recipe;

  const _RecipeCard({required this.recipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.recipeDetail,
          arguments: recipe.id,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // 이미지 영역
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.2,
                    child: recipe.imageUrl == null
                        ? Container(
                            color: AppColors.primaryLight,
                            child: const Icon(
                              Icons.restaurant_menu,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          )
                        : Image.network(
                            recipe.imageUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                  ),
                  // 아래쪽 그라데이션
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.45),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // 좋아요 아이콘 + 숫자
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Row(
                      children: [
                        Icon(
                          recipe.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: recipe.isLiked ? Colors.red : Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          recipe.likes.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 텍스트 영역
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        "${recipe.cookTimeMinutes}분",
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

// ─────────────────────────────────────────────
// ⭐ Shimmer용 스켈레톤 카드
// ─────────────────────────────────────────────
class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Container(
                width: double.infinity,
                height: 140,
                color: Colors.grey.shade300,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 14,
              width: 120,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 8),
            Container(
              height: 12,
              width: 80,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: Colors.grey.shade300,
            ),
          ],
        ),
      ),
    );
  }
}
