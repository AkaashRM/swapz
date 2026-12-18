import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'chat_service.dart';
import 'messages_page.dart';
import 'order_service.dart';
import 'seller_location_map.dart';
import 'wishlist_service.dart';

const Color _purple = Color(0xFF5B0EA6);
const Color _darkPurple = Color(0xFF4F0099);
const Color _dark = Color(0xFF16121F);
const Color _grey = Color(0xFF6B6B7B);

// Shows 125000 as 1,25,000 (Indian style)
String formatPrice(num price) {
  final s = price.round().toString();
  if (s.length <= 3) return '₹ $s';
  final last3 = s.substring(s.length - 3);
  final rest = s
      .substring(0, s.length - 3)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d\d)+$)'), (m) => '${m[1]},');
  return '₹ $rest,$last3';
}

// "2d 4h left", "5h 20m left", "12m left"
String timeLeftText(DateTime end) {
  final diff = end.difference(DateTime.now());
  if (diff.isNegative) return 'Expired';
  if (diff.inDays >= 1) {
    return '${diff.inDays}d ${diff.inHours % 24}h left';
  }
  if (diff.inHours >= 1) {
    return '${diff.inHours}h ${diff.inMinutes % 60}m left';
  }
  if (diff.inMinutes >= 1) return '${diff.inMinutes}m left';
  return 'Less than 1m left';
}

// "8 Dec 2026, 6:00 PM"
String formatDateTime(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final ampm = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${months[d.month - 1]} ${d.year}, $hour12:$minute $ampm';
}

class ListingDetailPage extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;

  const ListingDetailPage({super.key, required this.docId, required this.data});

  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  int _photoIndex = 0;
  bool _sending = false;

  List<String> get _photos {
    final raw = widget.data['photos'];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    return [];
  }

  String _postedText() {
    final ts = widget.data['createdAt'];
    if (ts is Timestamp) {
      final d = ts.toDate();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return 'Posted on ${d.day} ${months[d.month - 1]} ${d.year}';
    }
    return 'Posted just now';
  }

  Future<void> _requestToBuy() async {
    if (_sending) return;
    setState(() => _sending = true);

    final error = await requestToBuy(
      context,
      listingId: widget.docId,
      listing: widget.data,
    );

    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Request sent! Track it in the Orders tab.'),
      ),
    );
  }

  Future<void> _openSellerChat({
    required String sellerId,
    required String sellerName,
    required String listingTitle,
  }) async {
    final buyer = FirebaseAuth.instance.currentUser;
    if (buyer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to message the seller.')),
      );
      return;
    }
    if (sellerId.isEmpty || sellerId == buyer.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot message this seller.')),
      );
      return;
    }

    try {
      final conversation = await ChatService.openForListing(
        buyer: buyer,
        sellerId: sellerId,
        sellerName: sellerName,
        listingId: widget.docId,
        listingTitle: listingTitle,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatPage(conversation: conversation),
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open chat (${error.code}). Check your connection and Firestore chat rules.',
          ),
        ),
      );
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this conversation.')),
      );
    }
  }

  Widget _messageSellerButton({
    required String sellerId,
    required String sellerName,
    required String listingTitle,
  }) {
    return SizedBox(
      height: 56,
      child: OutlinedButton.icon(
        onPressed: () => _openSellerChat(
          sellerId: sellerId,
          sellerName: sellerName,
          listingTitle: listingTitle,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: _purple,
          side: const BorderSide(color: _purple),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        icon: const Icon(Icons.send_outlined, size: 18),
        label: const Text(
          'Message',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _primaryActionButton({required bool isOwner, required bool isSold}) {
    return GestureDetector(
      onTap: isSold && !isOwner
          ? null
          : () {
              if (isOwner) {
                _deleteListing();
              } else {
                _requestToBuy();
              }
            },
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: isOwner
              ? const LinearGradient(
                  colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                )
              : (isSold
                    ? const LinearGradient(
                        colors: [Color(0xFF9E9E9E), Color(0xFF757575)],
                      )
                    : const LinearGradient(colors: [_purple, _darkPurple])),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isOwner
                  ? Icons.delete_outline
                  : (isSold ? Icons.block : Icons.shopping_bag_outlined),
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                isOwner
                    ? 'Delete listing'
                    : (isSold
                          ? 'Sold'
                          : (_sending ? 'Sending...' : 'Request to buy')),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteListing() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete this listing?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('listings')
          .doc(widget.docId)
          .delete();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete. Please try again.')),
        );
      }
    }
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: _dark,
        ),
      ),
    );
  }

  Widget _photoArea() {
    final photos = _photos;
    if (photos.isEmpty) {
      return Container(
        height: 300,
        color: Colors.white,
        child: const Center(
          child: Icon(Icons.image_outlined, size: 60, color: _grey),
        ),
      );
    }
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: photos.length,
            onPageChanged: (i) => setState(() => _photoIndex = i),
            itemBuilder: (context, i) => Image.memory(
              base64Decode(photos[i]),
              fit: BoxFit.cover,
              width: double.infinity,
              gaplessPlayback: true,
            ),
          ),
          if (photos.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(photos.length, (i) {
                  final active = i == _photoIndex;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 12 : 8,
                    height: active ? 12 : 8,
                    decoration: BoxDecoration(
                      color: active ? Colors.white : const Color(0x88FFFFFF),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final double width = media.width > 430 ? 430 : media.width;

    final data = widget.data;
    final title = (data['title'] ?? '').toString();
    final description = (data['description'] ?? '').toString();
    final price = (data['price'] as num?) ?? 0;
    final category = (data['category'] ?? '').toString();
    final subcategory = (data['subcategory'] ?? '').toString();
    final condition = (data['condition'] ?? '').toString();
    final location = (data['location'] ?? '').toString();
    final sellerName = (data['sellerName'] ?? 'Swapz user').toString();
    final sellerId = (data['sellerId'] ?? '').toString();
    final expiresRaw = data['expiresAt'];
    final DateTime? expiresAt = expiresRaw is Timestamp
        ? expiresRaw.toDate()
        : null;
    final bool isSold = data['sold'] == true;

    final user = FirebaseAuth.instance.currentUser;
    final isOwner = user != null && user.uid == sellerId;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: width,
          height: media.height,
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 110),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _photoArea(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatPrice(price),
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: _purple,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: _dark,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (condition.isNotEmpty) _chip(condition),
                                if (category.isNotEmpty) _chip(category),
                                if (subcategory.isNotEmpty) _chip(subcategory),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 20,
                                  color: _grey,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: _grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 20,
                                  color: _grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _postedText(),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: _grey,
                                  ),
                                ),
                              ],
                            ),
                            if (expiresAt != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEEEE),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.timer_outlined,
                                      size: 22,
                                      color: Color(0xFFE53935),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Valid until ${formatDateTime(expiresAt)}\n${timeLeftText(expiresAt)}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFB71C1C),
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            const Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _dark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              description,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.4,
                                color: _dark,
                              ),
                            ),
                            const SizedBox(height: 22),
                            const Text(
                              'Seller location',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _dark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (location.trim().isNotEmpty) ...[
                              SellerLocationMap(location: location),
                              const SizedBox(height: 8),
                              Text(
                                'Approximate area: $location',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: _grey,
                                ),
                              ),
                            ] else
                              const Text(
                                'Seller location is unavailable.',
                                style: TextStyle(color: _grey),
                              ),
                            const SizedBox(height: 22),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFEFEDF6),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Color(0xFFEDE7F9),
                                    child: Icon(Icons.person, color: _purple),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Seller',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: _grey,
                                          ),
                                        ),
                                        Text(
                                          isOwner
                                              ? '$sellerName (you)'
                                              : sellerName,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: _dark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Back button
                Positioned(
                  top: 0,
                  left: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: CircleAvatar(
                        backgroundColor: const Color(0xCCFFFFFF),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: _dark),
                        ),
                      ),
                    ),
                  ),
                ),

                // Heart (save to wishlist)
                Positioned(
                  top: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: WishlistButton(listingId: widget.docId, size: 48),
                    ),
                  ),
                ),

                // Bottom action button
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: isOwner
                      ? _primaryActionButton(isOwner: true, isSold: isSold)
                      : Row(
                          children: [
                            Expanded(
                              child: _messageSellerButton(
                                sellerId: sellerId,
                                sellerName: sellerName,
                                listingTitle: title,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _primaryActionButton(
                                isOwner: false,
                                isSold: isSold,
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
    );
  }
}
