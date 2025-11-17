import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/providers/recipe_provider.dart';
import 'package:likecook_app/routes/app_routes.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipeProvider);
    final bookmarked = recipes.where((r) => r.isBookmarked).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('북마크')),
      body: bookmarked.isEmpty
          ? const Center(child: Text('아직 북마크한 레시피가 없어요 🥲'))
          : ListView.builder(
              itemCount: bookmarked.length,
              itemBuilder: (_, i) {
                final recipe = bookmarked[i];
                return ListTile(
                  title: Text(recipe.title),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.recipeDetail,
                      arguments: {'id': recipe.id},
                    );
                  },
                );
              },
            ),
    );
  }
}
