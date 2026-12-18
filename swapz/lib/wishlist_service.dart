import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Keeps the list of saved item ids for the logged-in user.
// Saved in Firestore at: users/{uid}/wishlist/{listingId}
class WishlistService {
  WishlistService._();
  static final WishlistService instance = WishlistService._();

  final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>({});

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _wishSub;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;

    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      _wishSub?.cancel();
      _wishSub = null;

      if (user == null) {
        ids.value = {};
        return;
      }

      _wishSub = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('wishlist')
          .snapshots()
          .listen(
        (snap) {
          ids.value = snap.docs.map((d) => d.id).toSet();
        },
        onError: (_) {},
      );
    });
  }

  // Adds the item if it is not saved, removes it if it is.
  // Returns an error message, or null when everything went fine.
  Future<String?> toggle(String listingId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Please sign in to save items';

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(listingId);

    try {
      if (ids.value.contains(listingId)) {
        await ref.delete();
      } else {
        await ref.set({
          'listingId': listingId,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
      return null;
    } catch (e) {
      return 'Could not update your wishlist. Please try again.';
    }
  }
}

// Removes an item for sure (used for items that no longer exist)
extension WishlistRemove on WishlistService {
  Future<void> remove(String listingId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('wishlist')
          .doc(listingId)
          .delete();
    } catch (_) {}
  }
}

// The round heart button shown on product cards and on the detail page
class WishlistButton extends StatefulWidget {
  final String listingId;
  final double size;

  const WishlistButton({
    super.key,
    required this.listingId,
    this.size = 36,
  });

  @override
  State<WishlistButton> createState() => _WishlistButtonState();
}

class _WishlistButtonState extends State<WishlistButton> {
  @override
  void initState() {
    super.initState();
    WishlistService.instance.start();
  }

  Future<void> _onTap() async {
    final error = await WishlistService.instance.toggle(widget.listingId);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: WishlistService.instance.ids,
      builder: (context, ids, _) {
        final saved = ids.contains(widget.listingId);
        return GestureDetector(
          onTap: _onTap,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: const BoxDecoration(
              color: Color(0xEBFFFFFF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              size: widget.size * 0.56,
              color: saved ? const Color(0xFFE53935) : const Color(0xFF16121F),
            ),
          ),
        );
      },
    );
  }
}
