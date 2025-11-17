import 'package:flutter/material.dart';
import 'package:likecook_app/screens/home/home_screen.dart';
import 'package:likecook_app/screens/search/search_screen.dart';
import 'package:likecook_app/screens/bookmarks/bookmarks_screen.dart';
import 'package:likecook_app/screens/settings/settings_screen.dart';
import 'package:likecook_app/screens/recipes/recipe_list_screen.dart';
import 'package:likecook_app/screens/recipes/recipe_detail_screen.dart';
import 'package:likecook_app/screens/popular/popular_recipes_screen.dart';

class AppRoutes {
  static const home = '/';
  static const search = '/search';
  static const recipeList = '/recipe-list';
  static const recipeDetail = '/recipe-detail';
  static const bookmarks = '/bookmarks';
  static const settings = '/settings';
  static const popular = '/popular';

  static Map<String, WidgetBuilder> get routes => {
    home: (context) => const HomeScreen(),
    search: (context) => const SearchScreen(),
    bookmarks: (context) => const BookmarksScreen(),
    settings: (context) => const SettingsScreen(),
    popular: (context) => const PopularRecipesScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == recipeList) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => RecipeListScreen(category: args['category']),
      );
    }

    if (settings.name == recipeDetail) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(recipeId: args['id']),
      );
    }

    return null;
  }
}
