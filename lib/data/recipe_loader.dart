import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:likecook_app/models/recipe.dart';

Future<List<Recipe>> loadRecipesFromJson() async {
  // pubspec.yaml 에 등록한 경로와 정확히 같아야 함
  const path = 'assets/data/recipes.json';

  // 1) JSON 문자열 읽기
  final jsonString = await rootBundle.loadString(path);

  // 2) 문자열 → List<dynamic>
  final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

  // 3) 각 요소를 Recipe.fromJson으로 변환
  return jsonList
      .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
      .toList();
}
