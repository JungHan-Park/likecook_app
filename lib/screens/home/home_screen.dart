import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/routes/app_routes.dart';
import 'package:likecook_app/theme/colors.dart';
import 'package:likecook_app/theme/text_styles.dart';
import 'package:likecook_app/utils/format.dart';
import 'package:likecook_app/screens/search/search_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _ingredientController = TextEditingController();
  final List<String> _selectedIngredients = [];
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipeProvider);
    final popular = [...recipes]..sort((a, b) => b.likes.compareTo(a.likes));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildTopSection(),
            const SizedBox(height: 20),

            /// 🔍 검색창 - SearchScreen으로 이동
            _buildSearchBar(),

            const SizedBox(height: 20),
            _buildIngredientInput(),
            const SizedBox(height: 20),
            _buildIngredientChips(),
            const SizedBox(height: 30),
            _buildCategorySection(),
            const SizedBox(height: 30),

            /// 인기 레시피 영역
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "오늘의 인기 레시피",
                    style: AppTextStyles.title.copyWith(fontSize: 20),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.popular,
                      ).then((_) => setState(() {}));
                    },
                    child: Text(
                      "전체보기 >",
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            /// 상위 2개만 표시
            for (int i = 0; i < (popular.length < 2 ? popular.length : 2); i++)
              _buildPopularRecipeCard(popular[i]),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // 🔍 검색창 UI + 네비게이션
  // ----------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.15),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: const [
              Icon(Icons.search, color: Colors.black54, size: 26),
              SizedBox(width: 10),
              Text(
                "오늘 뭐 만들어볼까요?",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // 인기 레시피 카드
  // ----------------------------------------------------------
  Widget _buildPopularRecipeCard(recipe) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRoutes.recipeDetail,
            arguments: {'id': recipe.id},
          ).then((_) => setState(() {}));
        },
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.network(
                  recipe.imageUrl ?? "",
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.title, style: AppTextStyles.title),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.favorite,
                          size: 18,
                          color: recipe.isLiked ? Colors.red : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(formatCount(recipe.likes)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // 기존 코드 유지
  // ----------------------------------------------------------

  Widget _buildTopSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7ED957), Color(0xFF36B37E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "LikeCook",
            style: AppTextStyles.headline.copyWith(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "오늘 뭐 해먹지?",
            style: AppTextStyles.body.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          controller: _ingredientController,
          decoration: InputDecoration(
            hintText: "재료를 입력하세요 (예: 계란, 양파)",
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.green),
              onPressed: () {
                final text = _ingredientController.text.trim();
                if (text.isNotEmpty) {
                  setState(() => _selectedIngredients.add(text));
                  _ingredientController.clear();
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIngredientChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: _selectedIngredients.map((ingredient) {
          return Chip(
            label: Text(ingredient),
            backgroundColor: AppColors.primaryLight,
            deleteIcon: const Icon(Icons.close),
            onDeleted: () {
              setState(() => _selectedIngredients.remove(ingredient));
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategorySection() {
    final categories = [
      {"name": "한식", "icon": Icons.rice_bowl},
      {"name": "양식", "icon": Icons.local_pizza},
      {"name": "일식", "icon": Icons.set_meal},
      {"name": "중식", "icon": Icons.ramen_dining},
      {"name": "디저트", "icon": Icons.cake},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "카테고리",
            style: AppTextStyles.title.copyWith(color: AppColors.primaryDark),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final item = categories[index];
              final label = item["name"] as String;
              final icon = item["icon"] as IconData;

              final isSelected = _selectedCategory == label;

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedCategory = label);
                  Navigator.pushNamed(
                    context,
                    AppRoutes.recipeList,
                    arguments: {"category": label},
                  ).then((_) {
                    setState(() => _selectedCategory = null);
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 80,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryLight : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.grey.withValues(alpha: 0.2),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        color: isSelected ? AppColors.primary : Colors.black54,
                        size: 30,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.primaryDark
                              : Colors.black87,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
