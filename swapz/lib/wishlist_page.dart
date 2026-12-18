import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'listing_card.dart';
import 'login_page.dart';
import 'wishlist_service.dart';

const Color _purple = Color(0xFF5B0EA6);
const Color _dark = Color(0xFF16121F);
const Color _grey = Color(0xFF6B6B7B);
const Color _navPurple = Color(0xFF6A4CC2);

// The Wishlist tab: all the items the user saved with the heart
class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  Stream<QuerySnapshot<Map<String, dynamic>>>? _stream;

  @override
  void initState() {
    super.initState();
    WishlistService.instance.start();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _stream = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('wishlist')
          .orderBy('addedAt', descending: true)
          .snapshots();
    }
  }

  Widget _message(String text, {Widget? action}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Icon(Icons.favorite_border, size: 46, color: _navPurple),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: _grey, height: 1.4),
          ),
          if (action != null) ...[
            const SizedBox(height: 16),
            action,
          ],
        ],
      ),
    );
  }

  Widget _content() {
    if (_stream == null) {
      return _message(
        'Sign in to save items to your wishlist.',
        action: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
          ),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (route) => false,
            );
          },
          child: const Text('Sign In', style: TextStyle(fontSize: 16)),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message('Could not load your wishlist.\nCheck your internet and the Firestore rules.');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return _message(
              'Your wishlist is empty.\nTap the heart on any item to save it here.');
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, i) => _WishlistItem(listingId: docs[i].id),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.favorite, size: 30, color: Color(0xFFE53935)),
              SizedBox(width: 8),
              Text(
                'Wishlist',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: _dark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Items you saved, all in one place.',
            style: TextStyle(fontSize: 15, color: _grey),
          ),
          const SizedBox(height: 18),
          _content(),
        ],
      ),
    );
  }
}

// Loads one saved item. Shows a small card if the seller removed it.
class _WishlistItem extends StatelessWidget {
  final String listingId;

  const _WishlistItem({required this.listingId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('listings')
          .doc(listingId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          );
        }

        final data = snapshot.data?.data();
        if (data == null) {
          // The listing was deleted
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEFEDF6)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.remove_shopping_cart_outlined,
                    size: 34, color: _grey),
                const SizedBox(height: 8),
                const Text(
                  'No longer available',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: _grey),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      WishlistService.instance.remove(listingId),
                  child: const Text('Remove'),
                ),
              ],
            ),
          );
        }

        return ListingCard(docId: listingId, data: data);
      },
    );
  }
}
