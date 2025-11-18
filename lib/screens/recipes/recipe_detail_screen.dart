import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/theme/colors.dart';
import 'package:likecook_app/theme/text_styles.dart';
import 'package:likecook_app/utils/format.dart';
import 'package:likecook_app/models/recipe.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  final String recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailState();
}

class _RecipeDetailState extends ConsumerState<RecipeDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));

    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipeProvider);
    final recipe = recipes.firstWhere((r) => r.id == widget.recipeId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: AppColors.primary,
            actions: [
              // ❤️ 좋아요 버튼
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

              const SizedBox(width: 10),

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
                  : CachedNetworkImage(
                      imageUrl: recipe.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (c, _) =>
                          Container(color: Colors.grey.shade200),
                      errorWidget: (c, _, __) =>
                          Container(color: Colors.grey.shade300),
                    ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 상단 태그 (카테고리 / 시간 / 난이도)
                      Row(
                        children: [
                          _buildTag(recipe.category),
                          const SizedBox(width: 10),
                          _buildIconText(
                            Icons.schedule,
                            "${recipe.cookTimeMinutes}분",
                          ),
                          const SizedBox(width: 10),
                          _buildIconText(Icons.bar_chart, recipe.difficulty),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // 재료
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

                      // 조리순서
                      Text("조리 순서", style: AppTextStyles.title),
                      const SizedBox(height: 12),
                      ..._buildSteps(recipe),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // 조리 순서 렌더링 (DB steps 기반)
  // -----------------------------
  List<Widget> _buildSteps(Recipe recipe) {
    final steps = recipe.steps;

    // 1) DB에 steps가 없을 경우 기본 4단계 제공
    if (steps.isEmpty) {
      final defaultSteps = [
        "모든 재료를 준비해주세요.",
        "필요한 재료를 손질합니다.",
        "팬을 달구고 재료를 넣어 조리합니다.",
        "맛을 보고 기호에 맞게 간을 한 뒤 접시에 담아 완성합니다.",
      ];

      return List.generate(
        defaultSteps.length,
        (index) => _buildNumberedStep(index + 1, defaultSteps[index]),
      );
    }

    // 2) DB에 steps가 있을 경우
    return List.generate(
      steps.length,
      (index) => _buildNumberedStep(index + 1, steps[index]),
    );
  }

  // -----------------------------
  // 조리 순서 한 줄 (● 1. 내용...)
  // -----------------------------
  Widget _buildNumberedStep(int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number. ",
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
  }

  // -----------------------------
  // 태그 UI (카테고리)
  // -----------------------------
  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

  // -----------------------------
  // 아이콘 + 텍스트 UI
  // -----------------------------
  Widget _buildIconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryDark),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.bodySecondary),
      ],
    );
  }
}
