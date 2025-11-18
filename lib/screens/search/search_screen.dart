import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/models/recipe.dart';
import 'package:likecook_app/providers/search_history_provider.dart';
import 'package:likecook_app/providers/recipe_search_provider.dart';
import 'package:likecook_app/theme/colors.dart';
import 'package:likecook_app/theme/text_styles.dart';
import 'package:likecook_app/screens/recipes/recipe_list_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  /// 포함 키워드
  List<String> includeKeywords = [];

  /// 제외 키워드
  List<String> excludeKeywords = [];

  /// 선택된 카테고리
  List<String> selectedCategories = [];

  /// 추천 검색어 리스트
  List<String> suggested = [];

  bool isSearching = false;
  bool showSuggestions = false;

  /// 카테고리 목록
  final List<String> categories = const ['한식', '양식', '일식', '중식', '디저트'];

  @override
  void initState() {
    super.initState();

    // 입력창 포커스가 사라지면 추천창 닫힘
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        setState(() => showSuggestions = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ==========================================================
  // 🔍 검색 실행
  // ==========================================================
  Future<void> _startSearch() async {
    _controller.clear();

    if (includeKeywords.isEmpty &&
        excludeKeywords.isEmpty &&
        selectedCategories.isEmpty) {
      return;
    }

    setState(() {
      isSearching = true;
      showSuggestions = false;
      suggested = [];
    });

    await ref
        .read(recipeSearchProvider.notifier)
        .search(
          include: includeKeywords,
          exclude: excludeKeywords,
          categories: selectedCategories,
        );

    if (includeKeywords.isNotEmpty) {
      await ref
          .read(searchHistoryProvider.notifier)
          .saveHistory(includeKeywords);
    }

    setState(() => isSearching = false);
    FocusScope.of(context).unfocus();
  }

  /// 엔터 → 키워드 추가 → 검색
  void _addKeywordFromField() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return;

    setState(() {
      includeKeywords.add(raw);
      _controller.clear();
      suggested = [];
      showSuggestions = false;
    });

    _startSearch();
  }

  // ==========================================================
  // 🧠 추천 검색어 로드
  // ==========================================================
  Future<void> _loadSuggestions(String text) async {
    final trimmed = text.trim();

    // 빈 문자열이면 추천 닫기
    if (trimmed.isEmpty) {
      setState(() {
        suggested = [];
        showSuggestions = false;
      });
      return;
    }

    setState(() => showSuggestions = true);

    final list = await ref
        .read(recipeSearchProvider.notifier)
        .suggestKeywords(trimmed);

    setState(() => suggested = list);
  }

  // ==========================================================
  // 🎛 필터 바텀시트
  // ==========================================================
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        List<String> tempExclude = List.from(excludeKeywords);
        List<String> tempCategories = List.from(selectedCategories);

        final TextEditingController excludeController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setModalState) {
            void addExclude() {
              final text = excludeController.text.trim();
              if (text.isEmpty) return;
              setModalState(() {
                tempExclude.add(text);
                excludeController.clear();
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 28,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 상단 헤더
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "필터",
                          style: AppTextStyles.headline.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempExclude.clear();
                              tempCategories.clear();
                            });
                          },
                          child: Text(
                            "초기화",
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // 카테고리 선택
                    Text("카테고리", style: AppTextStyles.title),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((label) {
                        final selected = tempCategories.contains(label);
                        return FilterChip(
                          label: Text(label),
                          showCheckmark: false,
                          selected: selected,
                          labelStyle: AppTextStyles.body.copyWith(
                            color: selected
                                ? AppColors.primaryDark
                                : Colors.black87,
                          ),
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.primaryLight,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : Colors.grey.withValues(alpha: 0.3),
                            ),
                          ),
                          onSelected: (value) {
                            setModalState(() {
                              value
                                  ? tempCategories.add(label)
                                  : tempCategories.remove(label);
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // 제외 키워드
                    Text("제외할 키워드", style: AppTextStyles.title),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: excludeController,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              hintText: "예) 매운맛, 땅콩",
                              border: UnderlineInputBorder(),
                            ),

                            // ✅ 엔터(완료)를 누르면 여기로 옴
                            onEditingComplete: () {
                              addExclude(); // 칩 추가 + 텍스트 비우기
                              // 필요하면 키보드 유지/닫기 동작은 여기서 조절 가능
                              // 키보드 굳이 닫고 싶으면 아래 줄 추가:
                              // FocusScope.of(context).unfocus();
                            },

                            // onSubmitted는 아예 안 써도 되지만,
                            // 혹시 모를 케이스를 위해 같이 써도 됨:
                            // onSubmitted: (_) => addExclude(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: addExclude,
                          icon: const Icon(Icons.add_circle),
                          color: Colors.redAccent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: List.generate(tempExclude.length, (i) {
                        return InputChip(
                          label: Text(
                            tempExclude[i],
                            style: AppTextStyles.body.copyWith(
                              color: Colors.red.shade700,
                            ),
                          ),
                          backgroundColor: Colors.red.shade50,
                          onDeleted: () {
                            setModalState(() => tempExclude.removeAt(i));
                          },
                        );
                      }),
                    ),

                    const SizedBox(height: 32),

                    // 적용 버튼
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          setState(() {
                            excludeKeywords = tempExclude;
                            selectedCategories = tempCategories;
                          });
                          Navigator.pop(context);
                          _startSearch();
                        },
                        child: const Text("필터 적용해서 검색"),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==========================================================
  // 🔷 UI 빌드
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    final results = ref.watch(recipeSearchProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryDark),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: _buildSearchField(),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.primaryDark),
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildSelectedChips(),
              Expanded(child: _buildResults(results)),
            ],
          ),

          // 🔥 추천 검색어 오버레이
          if (showSuggestions) _buildSuggestionOverlay(),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  //  검색창
  // ----------------------------------------------------------
  Widget _buildSearchField() {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      autofocus: true,
      textInputAction: TextInputAction.search,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: "재료나 요리 이름을 입력하세요 (예: 김치, 파스타)",
        hintStyle: AppTextStyles.bodySecondary,
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        suffixIcon: (_controller.text.isNotEmpty)
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18),
                color: Colors.grey,
                onPressed: () {
                  setState(() {
                    _controller.clear();
                    showSuggestions = false;
                    suggested = [];
                  });
                },
              )
            : null,
      ),
      onSubmitted: (_) => _addKeywordFromField(),
      onChanged: (text) => _loadSuggestions(text),
    );
  }

  // ----------------------------------------------------------
  //  선택된 요약칩들
  // ----------------------------------------------------------
  Widget _buildSelectedChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (includeKeywords.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: includeKeywords.map((kw) {
                return InputChip(
                  label: Text(kw),
                  backgroundColor: AppColors.primaryLight,
                  onDeleted: () {
                    setState(() {
                      includeKeywords.remove(kw);
                    });
                  },
                );
              }).toList(),
            ),

          if (selectedCategories.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: selectedCategories.map((c) {
                return InputChip(
                  label: Text("카테고리: $c"),
                  backgroundColor: AppColors.primaryLight.withValues(
                    alpha: 0.6,
                  ),
                  onDeleted: () {
                    setState(() {
                      selectedCategories.remove(c);
                    });
                  },
                );
              }).toList(),
            ),
          ],

          if (excludeKeywords.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: excludeKeywords.map((kw) {
                return InputChip(
                  label: Text(
                    kw,
                    style: AppTextStyles.body.copyWith(
                      color: Colors.red.shade700,
                    ),
                  ),
                  backgroundColor: Colors.red.shade50,
                  onDeleted: () {
                    setState(() {
                      excludeKeywords.remove(kw);
                    });
                  },
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 8),
          _buildHistorySection(),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  //  최근 검색어 섹션
  // ----------------------------------------------------------
  Widget _buildHistorySection() {
    final history = ref.watch(searchHistoryProvider);
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("최근 검색어", style: AppTextStyles.title),
            GestureDetector(
              onTap: () => ref.read(searchHistoryProvider.notifier).clear(),
              child: Text(
                "전체삭제",
                style: AppTextStyles.bodySecondary.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: List.generate(history.length, (i) {
            final keywords = history[i]; // List<String>
            final label = keywords.join(", "); // 화면에 보여줄 텍스트

            return InputChip(
              label: Text(label, style: AppTextStyles.bodySecondary),
              onPressed: () {
                setState(() {
                  includeKeywords = List.from(keywords);
                });
                _startSearch();
              },
              onDeleted: () {
                ref.read(searchHistoryProvider.notifier).removeHistory(i);
              },
            );
          }),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  //  추천 검색어 오버레이 (최종 안정버전)
  // ----------------------------------------------------------
  Widget _buildSuggestionOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => setState(() => showSuggestions = false),

        child: Column(
          children: [
            // ▶ 추천어 리스트
            Material(
              color: Colors.white,
              elevation: 4,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: suggested.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          "추천 검색어가 없습니다.",
                          style: AppTextStyles.bodySecondary,
                        ),
                      )
                    : ListView.builder(
                        itemCount: suggested.length,
                        shrinkWrap: true,
                        itemBuilder: (_, i) {
                          final s = suggested[i];

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              setState(() {
                                includeKeywords.add(s);
                                _controller.clear();
                                showSuggestions = false;
                                suggested = [];
                              });
                              _startSearch();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.search,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildHighlightedSuggestionText(s),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),

            // ▶ 빈 영역을 눌러 닫기
            Expanded(child: Container(color: Colors.transparent)),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // 추천어 강조
  // ----------------------------------------------------------
  Widget _buildHighlightedSuggestionText(String suggestion) {
    final q = _controller.text.trim();
    if (q.isEmpty) return Text(suggestion, style: AppTextStyles.body);

    final lower = suggestion.toLowerCase();
    final query = q.toLowerCase();
    final index = lower.indexOf(query);

    if (index == -1) return Text(suggestion, style: AppTextStyles.body);

    final before = suggestion.substring(0, index);
    final match = suggestion.substring(index, index + q.length);
    final after = suggestion.substring(index + q.length);

    return RichText(
      text: TextSpan(
        style: AppTextStyles.body,
        children: [
          TextSpan(text: before),
          TextSpan(
            text: match,
            style: AppTextStyles.body.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // 검색 결과
  // ----------------------------------------------------------
  Widget _buildResults(List<Recipe> results) {
    if (isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (results.isEmpty) {
      return const Center(child: Text("검색 결과가 없습니다."));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        itemCount: results.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.70,
          crossAxisSpacing: 12,
          mainAxisSpacing: 14,
        ),
        itemBuilder: (_, i) => RecipeListCard(recipe: results[i]),
      ),
    );
  }
}
