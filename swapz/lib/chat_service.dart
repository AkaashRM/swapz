import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatConversation {
  const ChatConversation({required this.reference, required this.data});

  final DocumentReference<Map<String, dynamic>> reference;
  final Map<String, dynamic> data;
}

class ChatService {
  ChatService._();

  static final _firestore = FirebaseFirestore.instance;

  static Stream<QuerySnapshot<Map<String, dynamic>>> conversationsFor(
    String userId,
  ) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> messagesFor(
    DocumentReference<Map<String, dynamic>> chat,
  ) {
    return chat
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Future<ChatConversation> openForListing({
    required User buyer,
    required String sellerId,
    required String sellerName,
    required String listingId,
    required String listingTitle,
  }) async {
    if (sellerId.isEmpty || sellerId == buyer.uid) {
      throw StateError('A conversation requires a different, valid seller.');
    }

    final participants = [buyer.uid, sellerId]..sort();
    final chatId = base64Url
        .encode(utf8.encode('$listingId\u0000${participants.join('\u0000')}'))
        .replaceAll('=', '');
    final chat = _firestore.collection('chats').doc(chatId);

    await _firestore.runTransaction<void>((transaction) async {
      final existing = await transaction.get(chat);
      if (existing.exists) {
        final data = existing.data()!;
        if (data['buyerId'] != buyer.uid ||
            data['sellerId'] != sellerId ||
            data['listingId'] != listingId) {
          throw StateError(
            'The conversation data does not match this listing.',
          );
        }
        return;
      }

      transaction.set(chat, {
        'participants': participants,
        'buyerId': buyer.uid,
        'sellerId': sellerId,
        'listingId': listingId,
        'listingTitle': listingTitle,
        'buyerName': _displayName(buyer, 'Buyer'),
        'sellerName': sellerName.trim().isEmpty ? 'Seller' : sellerName.trim(),
        'lastMessage': '',
        'lastMessageAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    final snapshot = await chat.get();
    final data = snapshot.data();
    if (data == null) {
      throw StateError('The conversation could not be loaded after creation.');
    }
    return ChatConversation(reference: chat, data: data);
  }

  static String _displayName(User user, String fallback) {
    final displayName = user.displayName?.trim() ?? '';
    if (displayName.isNotEmpty) return displayName;
    final emailName = user.email?.split('@').first.trim() ?? '';
    return emailName.isNotEmpty ? emailName : fallback;
  }
}
