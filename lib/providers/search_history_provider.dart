import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 최대 10개까지 저장
const _maxHistory = 10;

/// 검색 기록 Provider
final searchHistoryProvider =
    StateNotifierProvider<SearchHistoryNotifier, List<List<String>>>((ref) {
      return SearchHistoryNotifier()..loadHistory();
    });

class SearchHistoryNotifier extends StateNotifier<List<List<String>>> {
  SearchHistoryNotifier() : super([]);

  /// SharedPreferences 키
  final _key = "search_history";

  /// 저장된 기록 불러오기
  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    state = list
        .map((e) => e.split(',')) // "토마토,계란" → ["토마토", "계란"]
        .toList();
  }

  /// 검색 기록 저장
  Future<void> saveHistory(List<String> keywords) async {
    final prefs = await SharedPreferences.getInstance();

    // 중복 제거
    state.removeWhere(
      (item) =>
          item.length == keywords.length &&
          item.every((i) => keywords.contains(i)),
    );

    // 맨 앞에 추가
    state.insert(0, keywords);

    // 10개 초과 삭제
    if (state.length > _maxHistory) {
      state = state.sublist(0, _maxHistory);
    }

    // 문자열로 변환 후 저장
    final encoded = state.map((e) => e.join(',')).toList();
    prefs.setStringList(_key, encoded);
  }

  /// 개별 삭제
  Future<void> removeHistory(int index) async {
    final prefs = await SharedPreferences.getInstance();
    state.removeAt(index);
    prefs.setStringList(_key, state.map((e) => e.join(',')).toList());
  }

  /// 전체 삭제
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    state = [];
    prefs.remove(_key);
  }
}
