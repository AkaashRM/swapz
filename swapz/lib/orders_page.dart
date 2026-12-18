import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'listing_detail_page.dart';
import 'login_page.dart';
import 'order_service.dart';

const Color _purple = Color(0xFF5B0EA6);
const Color _dark = Color(0xFF16121F);
const Color _grey = Color(0xFF6B6B7B);
const Color _navPurple = Color(0xFF6A4CC2);

// The Orders tab: what I asked to buy, and requests for my items
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  Stream<QuerySnapshot<Map<String, dynamic>>>? _buyingStream;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _sellingStream;
  bool _showSelling = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final orders = FirebaseFirestore.instance.collection('orders');
      _buyingStream = orders.where('buyerId', isEqualTo: user.uid).snapshots();
      _sellingStream =
          orders.where('sellerId', isEqualTo: user.uid).snapshots();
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
          const Icon(Icons.inventory_2_outlined, size: 46, color: _navPurple),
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

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? _purple : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : _grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          _tab('My purchases', !_showSelling,
              () => setState(() => _showSelling = false)),
          _tab('Requests received', _showSelling,
              () => setState(() => _showSelling = true)),
        ],
      ),
    );
  }

  int _millis(Map<String, dynamic> data) {
    final t = data['createdAt'];
    if (t is Timestamp) return t.millisecondsSinceEpoch;
    return DateTime.now().millisecondsSinceEpoch; // just created
  }

  Widget _list(Stream<QuerySnapshot<Map<String, dynamic>>> stream,
      bool asSeller) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message(
              'Could not load orders.\nCheck your internet and the Firestore rules.');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final docs = [...(snapshot.data?.docs ?? [])]
          ..sort((a, b) => _millis(b.data()).compareTo(_millis(a.data())));

        if (docs.isEmpty) {
          return _message(asSeller
              ? 'No requests yet.\nWhen someone wants your item, it shows up here.'
              : 'No orders yet.\nOpen any item and tap Request to buy.');
        }

        return Column(
          children: [
            for (final d in docs)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _OrderCard(doc: d, asSeller: asSeller),
              ),
          ],
        );
      },
    );
  }

  Widget _content() {
    if (_buyingStream == null || _sellingStream == null) {
      return _message(
        'Sign in to see your orders.',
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

    return Column(
      children: [
        _toggle(),
        const SizedBox(height: 16),
        _showSelling
            ? _list(_sellingStream!, true)
            : _list(_buyingStream!, false),
      ],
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
              Icon(Icons.inventory_2_outlined, size: 30, color: _purple),
              SizedBox(width: 8),
              Text(
                'Orders',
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
            'Track what you asked to buy and the requests for your items.',
            style: TextStyle(fontSize: 15, color: _grey, height: 1.35),
          ),
          const SizedBox(height: 18),
          _content(),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool asSeller;

  const _OrderCard({required this.doc, required this.asSeller});

  String _statusLabel(String s) {
    switch (s) {
      case 'requested':
        return asSeller ? 'New request' : 'Waiting for seller';
      case 'accepted':
        return 'Accepted';
      case 'declined':
        return 'Declined';
      case 'cancelled':
        return 'Cancelled';
      case 'completed':
        return asSeller ? 'Sold' : 'Completed';
      default:
        return s;
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'requested':
        return const Color(0xFFFF8A00);
      case 'accepted':
        return const Color(0xFF2E9E4F);
      case 'declined':
        return const Color(0xFFE53935);
      case 'cancelled':
        return const Color(0xFF8A8A98);
      case 'completed':
        return _purple;
      default:
        return _grey;
    }
  }

  Future<void> _change(BuildContext context, String status) async {
    final data = doc.data();
    final error = await updateOrderStatus(
      context,
      doc.id,
      status,
      listingId: data['listingId']?.toString(),
    );
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Widget _thumb(String cover) {
    if (cover.isEmpty) {
      return Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.image_outlined, color: _grey),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.memory(
        base64Decode(cover),
        width: 84,
        height: 84,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }

  Widget _filledButton(String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _outlinedButton(String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final status = (data['status'] ?? '').toString();
    final title = (data['title'] ?? '').toString();
    final price = (data['price'] as num?) ?? 0;
    final cover = (data['cover'] ?? '').toString();
    final otherName = asSeller
        ? (data['buyerName'] ?? 'Buyer').toString()
        : (data['sellerName'] ?? 'Seller').toString();

    final createdRaw = data['createdAt'];
    final dateText = createdRaw is Timestamp
        ? formatDateTime(createdRaw.toDate())
        : 'Just now';

    // Phone number of the other person, shown after the seller accepts
    final phone = asSeller
        ? (data['buyerPhone'] ?? '').toString()
        : (data['sellerPhone'] ?? '').toString();
    final showContact =
        (status == 'accepted' || status == 'completed') && phone.isNotEmpty;

    // Buttons
    Widget? actions;
    if (asSeller && status == 'requested') {
      actions = Row(
        children: [
          _outlinedButton(
              'Decline', const Color(0xFFE53935), () => _change(context, 'declined')),
          const SizedBox(width: 10),
          _filledButton(
              'Accept', const Color(0xFF2E9E4F), () => _change(context, 'accepted')),
        ],
      );
    } else if (asSeller && status == 'accepted') {
      actions = Row(
        children: [
          _filledButton('Mark as sold', _purple, () => _change(context, 'completed')),
        ],
      );
    } else if (!asSeller && (status == 'requested' || status == 'accepted')) {
      actions = Row(
        children: [
          _outlinedButton('Cancel request', const Color(0xFFE53935),
              () => _change(context, 'cancelled')),
        ],
      );
    }

    final statusColor = _statusColor(status);

    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _thumb(cover),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _dark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatPrice(price),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _purple,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      asSeller ? 'Buyer: $otherName' : 'Seller: $otherName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: _grey),
                    ),
                    Text(
                      dateText,
                      style: const TextStyle(fontSize: 12, color: _grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(30),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _statusLabel(status),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
          if (showContact) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF7EE),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    asSeller ? 'Buyer phone: +91 $phone' : 'Seller phone: +91 $phone',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E6B36),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Call or message to meet and pay in person.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF1E6B36)),
                  ),
                ],
              ),
            ),
          ],
          if (actions != null) ...[
            const SizedBox(height: 12),
            actions,
          ],
        ],
      ),
    );
  }
}
