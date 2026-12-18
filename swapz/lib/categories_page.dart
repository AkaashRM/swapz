import 'package:flutter/material.dart';

import 'categories_data.dart';
import 'category_detail_screen.dart';
import 'product_list_screen.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static const kDark = Color(0xFF16121F);
  static const kGrey = Color(0xFF6B6B7B);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final width = media.width > 430 ? 430.0 : media.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: width,
          height: media.height,
          child: Container(
            color: Colors.white,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: kDark),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'All Categories',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: kDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                      itemCount: kCategories.length,
                      itemBuilder: (context, index) {
                        return _CategoryCard(
                          key: ValueKey(kCategories[index].id),
                          category: kCategories[index],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  const _CategoryCard({super.key, required this.category});

  final Category category;

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  static const _dark = Color(0xFF16121F);
  static const _grey = Color(0xFF6B6B7B);
  bool _expanded = false;

  void _openCategory() {
    Navigator.push(context, CategoryDetailScreen.route(widget.category));
  }

  void _openSubCategory(SubCategory subCategory) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductListScreen(
          categoryId: widget.category.id,
          subCategoryId: subCategory.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final hasSubCategories = category.subCategories.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _openCategory,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: category.color.withAlpha(30),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              category.icon,
                              color: category.color,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: _dark,
                                  ),
                                ),
                                Text(
                                  '${category.subCategories.length} sub-categories',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: _grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: hasSubCategories
                      ? (_expanded ? 'Collapse category' : 'Expand category')
                      : 'Open category',
                  onPressed: hasSubCategories
                      ? () => setState(() => _expanded = !_expanded)
                      : _openCategory,
                  icon: Icon(
                    hasSubCategories
                        ? (_expanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down)
                        : Icons.chevron_right,
                    color: _dark,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            if (_expanded && hasSubCategories)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: category.subCategories.map((subCategory) {
                      return ActionChip(
                        onPressed: () => _openSubCategory(subCategory),
                        avatar: Icon(
                          subCategory.icon,
                          size: 17,
                          color: category.color,
                        ),
                        label: Text(subCategory.name),
                        labelStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _dark,
                        ),
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
