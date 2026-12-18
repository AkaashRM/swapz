import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'listing_detail_page.dart';
import 'wishlist_service.dart';

const Color _purple = Color(0xFF5B0EA6);
const Color _dark = Color(0xFF16121F);
const Color _grey = Color(0xFF6B6B7B);

// One product card, used on Home and on the Instant tab
class ListingCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;

  const ListingCard({super.key, required this.docId, required this.data});

  @override
  Widget build(BuildContext context) {
    final raw = data['photos'];
    final photos =
        raw is List ? raw.map((e) => e.toString()).toList() : <String>[];
    final price = (data['price'] as num?) ?? 0;

    final expiresRaw = data['expiresAt'];
    final DateTime? expiresAt =
        expiresRaw is Timestamp ? expiresRaw.toDate() : null;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ListingDetailPage(docId: docId, data: data),
          ),
        );
      },
      child: Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    photos.isEmpty
                        ? Container(
                            color: Colors.white,
                            child: const Icon(Icons.image_outlined,
                                size: 40, color: _grey),
                          )
                        : Image.memory(
                            base64Decode(photos.first),
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                    if (data['sold'] == true)
                      Container(
                        color: const Color(0xAAFFFFFF),
                        child: const Center(
                          child: Text(
                            'SOLD',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF16121F),
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    if (expiresAt != null)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: _ExpiryBadge(expiresAt: expiresAt),
                      ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: WishlistButton(listingId: docId, size: 34),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatPrice(price),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _purple,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (data['title'] ?? '').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: _dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 15, color: _grey),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            (data['location'] ?? '').toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: _grey),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Small "2d 4h left" label on top of the photo
class _ExpiryBadge extends StatelessWidget {
  final DateTime expiresAt;

  const _ExpiryBadge({required this.expiresAt});

  @override
  Widget build(BuildContext context) {
    final urgent = expiresAt.difference(DateTime.now()).inHours < 24;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: urgent ? const Color(0xE6E53935) : const Color(0xB3000000),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            timeLeftText(expiresAt),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
