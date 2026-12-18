import 'package:flutter/material.dart';

import 'categories_data.dart';
import 'product_list_screen.dart';

class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({super.key, required this.category});

  final Category category;

  static const _dark = Color(0xFF16121F);
  static const _grey = Color(0xFF6B6B7B);

  static PageRoute<void> route(Category category) {
    return PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) =>
          CategoryDetailScreen(category: category),
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final position = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation);
        return SlideTransition(position: position, child: child);
      },
    );
  }

  void _openSubCategory(BuildContext context, SubCategory subCategory) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductListScreen(
          categoryId: category.id,
          subCategoryId: subCategory.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final width = media.width > 430 ? 430.0 : media.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(category.name),
        backgroundColor: Colors.white,
        foregroundColor: _dark,
        elevation: 0,
      ),
      body: Center(
        child: SizedBox(
          width: width,
          child: Container(
            color: Colors.white,
            child: category.subCategories.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.category_outlined, size: 56, color: _grey),
                          SizedBox(height: 12),
                          Text(
                            'No sub-categories available yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: _grey),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: category.subCategories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final subCategory = category.subCategories[index];
                      return Material(
                        color: Colors.white,
                        elevation: 3,
                        shadowColor: const Color(0x1A000000),
                        borderRadius: BorderRadius.circular(18),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: category.color.withAlpha(30),
                            child: Icon(
                              subCategory.icon,
                              color: category.color,
                            ),
                          ),
                          title: Text(
                            subCategory.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _dark,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: _dark,
                          ),
                          onTap: () => _openSubCategory(context, subCategory),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}
