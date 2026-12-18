import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color _purple = Color(0xFF5B0EA6);

// ---------------------------------------------------------------
// Phone number (saved in users/{uid}), shared only inside an order
// ---------------------------------------------------------------

Future<String?> getSavedPhone() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return null;
  try {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final phone = snap.data()?['phone'];
    if (phone is String && phone.trim().isNotEmpty) return phone.trim();
  } catch (_) {}
  return null;
}

// Returns the saved phone number. If there is none, asks for it once.
Future<String?> ensurePhone(BuildContext context) async {
  final existing = await getSavedPhone();
  if (existing != null) return existing;
  if (!context.mounted) return null;

  final controller = TextEditingController();

  final phone = await showDialog<String>(
    context: context,
    builder: (ctx) {
      String? error;
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: const Text('Your phone number'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'It is shared only with the other person in this order, so you can meet and pay in person.',
                  style: TextStyle(fontSize: 14, height: 1.35),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: InputDecoration(
                    prefixText: '+91 ',
                    labelText: '10 digit number',
                    errorText: error,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  final value = controller.text.trim();
                  if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                    setDialogState(() => error = 'Enter a valid 10 digit number');
                    return;
                  }
                  Navigator.pop(ctx, value);
                },
                child: const Text('Save',
                    style: TextStyle(
                        color: _purple, fontWeight: FontWeight.w700)),
              ),
            ],
          );
        },
      );
    },
  );

  if (phone == null) return null;

  final user = FirebaseAuth.instance.currentUser;
  if (user != null) {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'phone': phone}, SetOptions(merge: true));
    } catch (_) {}
  }
  return phone;
}

// ---------------------------------------------------------------
// Orders: collection "orders"
// status: requested -> accepted / declined / cancelled -> completed
// ---------------------------------------------------------------

// Returns null when the request was sent, otherwise a message to show.
Future<String?> requestToBuy(
  BuildContext context, {
  required String listingId,
  required Map<String, dynamic> listing,
}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return 'Please sign in to buy items';
  if (listing['sellerId'] == user.uid) return 'This is your own listing';
  if (listing['sold'] == true) return 'This item is already sold';

  try {
    final existing = await FirebaseFirestore.instance
        .collection('orders')
        .where('buyerId', isEqualTo: user.uid)
        .where('listingId', isEqualTo: listingId)
        .get();
    final hasActive = existing.docs.any((d) {
      final s = d.data()['status'];
      return s == 'requested' || s == 'accepted';
    });
    if (hasActive) {
      return 'You already requested this item. See the Orders tab.';
    }
  } catch (_) {
    return 'Could not check your orders. Please try again.';
  }

  if (!context.mounted) return null;
  final phone = await ensurePhone(context);
  if (phone == null) {
    return 'A phone number is needed so the seller can contact you.';
  }

  final photos = listing['photos'];
  final cover =
      (photos is List && photos.isNotEmpty) ? photos.first.toString() : '';
  final buyerName = (user.displayName ?? '').trim().isEmpty
      ? 'Swapz user'
      : user.displayName!.trim();

  try {
    await FirebaseFirestore.instance.collection('orders').add({
      'listingId': listingId,
      'title': (listing['title'] ?? '').toString(),
      'price': listing['price'] ?? 0,
      'cover': cover,
      'sellerId': listing['sellerId'],
      'sellerName': (listing['sellerName'] ?? 'Swapz user').toString(),
      'buyerId': user.uid,
      'buyerName': buyerName,
      'buyerPhone': phone,
      'status': 'requested',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return null;
  } on FirebaseException catch (e) {
    return e.code == 'permission-denied'
        ? 'Not allowed. Please check the Firestore rules.'
        : 'Could not send the request (${e.code}).';
  } catch (_) {
    return 'Something went wrong. Please try again.';
  }
}

// Returns null when it worked, otherwise a message to show.
Future<String?> updateOrderStatus(
  BuildContext context,
  String orderId,
  String status, {
  String? listingId,
}) async {
  try {
    final changes = <String, dynamic>{
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (status == 'accepted') {
      final phone = await ensurePhone(context);
      if (phone == null) {
        return 'A phone number is needed so the buyer can contact you.';
      }
      changes['sellerPhone'] = phone;
    }

    await FirebaseFirestore.instance
        .collection('orders')
        .doc(orderId)
        .update(changes);

    // When the seller marks it sold, hide the listing from the app
    if (status == 'completed' && listingId != null && listingId.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('listings')
          .doc(listingId)
          .update({'sold': true});
    }
    return null;
  } on FirebaseException catch (e) {
    return e.code == 'permission-denied'
        ? 'Not allowed. Please check the Firestore rules.'
        : 'Could not update the order (${e.code}).';
  } catch (_) {
    return 'Something went wrong. Please try again.';
  }
}
