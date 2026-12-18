import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'categories_data.dart';
import 'listing_card.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({
    super.key,
    required this.categoryId,
    required this.subCategoryId,
  });

  final String categoryId;
  final String subCategoryId;

  static const _dark = Color(0xFF16121F);
  static const _grey = Color(0xFF6B6B7B);

  @override
  Widget build(BuildContext context) {
    final category = kCategories.firstWhere(
      (category) => category.id == categoryId,
    );
    final subCategory = category.subCategories.firstWhere(
      (subCategory) => subCategory.id == subCategoryId,
    );
    final media = MediaQuery.of(context).size;
    final width = media.width > 430 ? 430.0 : media.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(subCategory.name),
        backgroundColor: Colors.white,
        foregroundColor: _dark,
        elevation: 0,
      ),
      body: Center(
        child: SizedBox(
          width: width,
          height: media.height - kToolbarHeight,
          child: Container(
            color: Colors.white,
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('listings')
                  .where('category', isEqualTo: category.name)
                  .where('subcategory', isEqualTo: subCategory.name)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Could not load products. Check your internet connection and Firestore rules.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _grey),
                      ),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final now = DateTime.now();
                final docs = (snapshot.data?.docs ?? []).where((doc) {
                  final data = doc.data();
                  if (data['sold'] == true) return false;
                  final expiresAt = data['expiresAt'];
                  return !(expiresAt is Timestamp &&
                      expiresAt.toDate().isBefore(now));
                }).toList();

                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No ${subCategory.name.toLowerCase()} listed yet.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _grey, fontSize: 16),
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: docs.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return ListingCard(docId: doc.id, data: doc.data());
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
