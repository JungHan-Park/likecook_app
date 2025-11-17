import 'package:likecook_app/models/recipe.dart';

final List<Recipe> dummyRecipes = [
  Recipe(
    id: 'r1',
    title: '간장 계란밥',
    category: '한식',
    imageUrl: null,
    cookTimeMinutes: 5,
    difficulty: '초급',
    mainIngredients: ['밥', '계란', '간장', '참기름'],
    likes: 0,
  ),
  Recipe(
    id: 'r2',
    title: '토마토 파스타',
    category: '양식',
    imageUrl: null,
    cookTimeMinutes: 20,
    difficulty: '중급',
    mainIngredients: ['스파게티 면', '토마토 소스', '마늘'],
    likes: 0,
  ),
  Recipe(
    id: 'r3',
    title: '버터 간장 새우구이',
    category: '한식',
    imageUrl: null,
    cookTimeMinutes: 15,
    difficulty: '중급',
    mainIngredients: ['새우', '버터', '간장', '후추'],
    likes: 0,
  ),
  Recipe(
    id: 'r4',
    title: '연어 포케',
    category: '일식',
    imageUrl: null,
    cookTimeMinutes: 25,
    difficulty: '고급',
    mainIngredients: ['연어', '밥', '아보카도', '간장 소스'],
    likes: 0,
  ),
];
