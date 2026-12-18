import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'listing_detail_page.dart';

const Color _dark = Color(0xFF16121F);
const Color _grey = Color(0xFF6B6B7B);
const Color _navPurple = Color(0xFF6A4CC2);
const Color _swipeGreen = Color(0xFF45B982);
const Color _swipeRed = Color(0xFFE45B62);

class InstantPage extends StatefulWidget {
  const InstantPage({super.key});

  @override
  State<InstantPage> createState() => _InstantPageState();
}

class _InstantPageState extends State<InstantPage>
    with SingleTickerProviderStateMixin {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream;
  late final AnimationController _swipeController;
  final Set<String> _dismissedIds = {};
  Timer? _timer;
  Offset _dragOffset = Offset.zero;
  Offset _animationStart = Offset.zero;
  Offset _animationEnd = Offset.zero;
  bool _isAnimating = false;
  bool? _horizontalGesture;

  Offset get _displayOffset => _isAnimating
      ? Offset.lerp(
          _animationStart,
          _animationEnd,
          Curves.easeOutCubic.transform(_swipeController.value),
        )!
      : _dragOffset;

  @override
  void initState() {
    super.initState();
    _stream = FirebaseFirestore.instance
        .collection('listings')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots();
    _swipeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _swipeController.dispose();
    super.dispose();
  }

  void _animateTo(Offset target, {required VoidCallback onComplete}) {
    _animationStart = _dragOffset;
    _animationEnd = target;
    _swipeController.duration = const Duration(milliseconds: 320);
    _isAnimating = true;
    _swipeController.forward(from: 0).whenCompleteOrCancel(() {
      if (!mounted) return;
      onComplete();
    });
  }

  void _finishSwipe({
    required int direction,
    required double cardWidth,
    required String docId,
    required Map<String, dynamic> data,
  }) {
    _horizontalGesture = null;
    _animateTo(
      Offset(direction * cardWidth * 1.45, _dragOffset.dy + 30),
      onComplete: () {
        setState(() {
          _dismissedIds.add(docId);
          _dragOffset = Offset.zero;
          _isAnimating = false;
        });
        if (direction > 0) {
          Navigator.of(context).push(
            PageRouteBuilder<void>(
              transitionDuration: const Duration(milliseconds: 280),
              pageBuilder: (context, animation, secondaryAnimation) =>
                  ListingDetailPage(docId: docId, data: data),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    );
                    return FadeTransition(
                      opacity: curved,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(curved),
                        child: child,
                      ),
                    );
                  },
            ),
          );
        }
      },
    );
  }

  void _resetCard() {
    _horizontalGesture = null;
    _animateTo(
      Offset.zero,
      onComplete: () {
        setState(() {
          _dragOffset = Offset.zero;
          _isAnimating = false;
        });
      },
    );
  }

  Color _backgroundColor(double cardWidth, Offset dragOffset) {
    final progress = (dragOffset.dx.abs() / (cardWidth * 0.62))
        .clamp(0.0, 1.0)
        .toDouble();
    final target = dragOffset.dx >= 0 ? _swipeGreen : _swipeRed;
    return Color.lerp(Colors.white, target, progress)!;
  }

  Widget _emptyMessage(String text) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt, size: 46, color: _navPurple),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: _grey, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _emptyMessage(
            'Could not load items.\nCheck your internet and try again.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final now = DateTime.now();
        final docs = (snapshot.data?.docs ?? []).where((doc) {
          final data = doc.data();
          final expiry = data['expiresAt'];
          return data['sold'] != true &&
              !_dismissedIds.contains(doc.id) &&
              !(expiry is Timestamp && !expiry.toDate().isAfter(now));
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = math.min(constraints.maxWidth - 40, 390.0);
            return AnimatedBuilder(
              animation: _swipeController,
              builder: (context, child) => Container(
                color: _backgroundColor(cardWidth, _displayOffset),
                child: child,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 104),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.bolt, size: 32, color: Color(0xFFFF8A00)),
                        SizedBox(width: 6),
                        Text(
                          'Instant',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w800,
                            color: _dark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Swipe right to view - left to skip',
                      style: TextStyle(fontSize: 14, color: _grey),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: docs.isEmpty
                          ? _emptyMessage(
                              snapshot.data?.docs.isEmpty ?? true
                                  ? 'No products to discover yet.\nPost an item from SELL.'
                                  : "You're all caught up.\nNew instant finds will appear here.",
                            )
                          : Center(
                              child: SizedBox(
                                width: cardWidth,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    if (docs.length > 1)
                                      Positioned.fill(
                                        top: 10,
                                        child: Transform.scale(
                                          scale: 0.96,
                                          alignment: Alignment.bottomCenter,
                                          child: _ProductSwipeCard(
                                            key: ValueKey(
                                              'behind-${docs[1].id}',
                                            ),
                                            data: docs[1].data(),
                                            isBehind: true,
                                          ),
                                        ),
                                      ),
                                    AnimatedBuilder(
                                      animation: _swipeController,
                                      builder: (context, child) {
                                        final dragOffset = _displayOffset;
                                        final dragProgress =
                                            (dragOffset.dx.abs() /
                                                    (cardWidth * 0.5))
                                                .clamp(0.0, 1.0)
                                                .toDouble();
                                        final cardRotation =
                                            (dragOffset.dx / cardWidth * 0.38)
                                                .clamp(-0.42, 0.42)
                                                .toDouble();
                                        return Positioned.fill(
                                          child: Transform.translate(
                                            offset: dragOffset,
                                            child: Transform.scale(
                                              scale: 1 + dragProgress * 0.015,
                                              child: Transform.rotate(
                                                angle: cardRotation,
                                                child: child,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onPanStart: (_) {
                                          _horizontalGesture = null;
                                        },
                                        onPanUpdate: (details) {
                                          if (_isAnimating) return;
                                          _horizontalGesture ??=
                                              details.delta.dx.abs() >
                                              details.delta.dy.abs();
                                          if (_horizontalGesture != true) {
                                            return;
                                          }
                                          setState(() {
                                            _dragOffset += Offset(
                                              details.delta.dx,
                                              details.delta.dy * 0.28,
                                            );
                                          });
                                        },
                                        onPanEnd: (details) {
                                          if (_horizontalGesture != true) {
                                            _resetCard();
                                            return;
                                          }
                                          final threshold = cardWidth * 0.24;
                                          final velocity = details
                                              .velocity
                                              .pixelsPerSecond
                                              .dx;
                                          final direction = _dragOffset.dx >= 0
                                              ? 1
                                              : -1;
                                          if (_dragOffset.dx.abs() >=
                                                  threshold ||
                                              (velocity.abs() > 900 &&
                                                  _dragOffset.dx.abs() > 36)) {
                                            _finishSwipe(
                                              direction: velocity.abs() > 900
                                                  ? (velocity > 0 ? 1 : -1)
                                                  : direction,
                                              cardWidth: cardWidth,
                                              docId: docs.first.id,
                                              data: docs.first.data(),
                                            );
                                          } else {
                                            _resetCard();
                                          }
                                        },
                                        onPanCancel: _resetCard,
                                        child: _ProductSwipeCard(
                                          key: ValueKey(
                                            'front-${docs.first.id}',
                                          ),
                                          data: docs.first.data(),
                                          isBehind: false,
                                          swipeDirection: _displayOffset.dx >= 0
                                              ? 1
                                              : -1,
                                          dragProgress:
                                              (_displayOffset.dx.abs() /
                                                      (cardWidth * 0.5))
                                                  .clamp(0.0, 1.0)
                                                  .toDouble(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                    if (docs.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _SwipeButton(
                              icon: Icons.close,
                              color: _swipeRed,
                              onTap: _isAnimating
                                  ? null
                                  : () => _finishSwipe(
                                      direction: -1,
                                      cardWidth: cardWidth,
                                      docId: docs.first.id,
                                      data: docs.first.data(),
                                    ),
                            ),
                            const SizedBox(width: 34),
                            _SwipeButton(
                              icon: Icons.favorite,
                              color: _swipeGreen,
                              large: true,
                              onTap: _isAnimating
                                  ? null
                                  : () => _finishSwipe(
                                      direction: 1,
                                      cardWidth: cardWidth,
                                      docId: docs.first.id,
                                      data: docs.first.data(),
                                    ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ProductSwipeCard extends StatelessWidget {
  const _ProductSwipeCard({
    super.key,
    required this.data,
    required this.isBehind,
    this.swipeDirection = 1,
    this.dragProgress = 0,
  });

  final Map<String, dynamic> data;
  final bool isBehind;
  final int swipeDirection;
  final double dragProgress;

  @override
  Widget build(BuildContext context) {
    final rawPhotos = data['photos'];
    final photos = rawPhotos is List
        ? rawPhotos.map((photo) => photo.toString()).toList()
        : <String>[];
    final price = (data['price'] as num?) ?? 0;
    final category = (data['subcategory'] ?? data['category'] ?? '').toString();
    final description = (data['description'] ?? '').toString();
    final expires = data['expiresAt'];
    final expiry = expires is Timestamp ? expires.toDate() : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF241A35)
                .withValues(alpha: isBehind ? 0.08 : 0.17),
            blurRadius: isBehind ? 12 : 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (photos.isNotEmpty)
                    Image.memory(
                      base64Decode(photos.first),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (context, error, stackTrace) =>
                          _imagePlaceholder(),
                    )
                  else
                    _imagePlaceholder(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.22),
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.32),
                        ],
                        stops: const [0, 0.18, 0.62, 1],
                      ),
                    ),
                  ),
                  if (category.isNotEmpty)
                    Positioned(
                      left: 16,
                      top: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          category,
                          style: const TextStyle(
                            color: _dark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  if (expiry != null)
                    Positioned(
                      left: 16,
                      bottom: 14,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            timeLeftText(expiry),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              shadows: [
                                Shadow(blurRadius: 4, color: Colors.black54),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!isBehind && dragProgress > 0.08)
                    Positioned(
                      top: 38,
                      left: swipeDirection < 0 ? null : 18,
                      right: swipeDirection > 0 ? null : 18,
                      child: IgnorePointer(
                        child: Transform.rotate(
                          angle: swipeDirection > 0 ? -0.12 : 0.12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color:
                                    (swipeDirection > 0
                                            ? _swipeGreen
                                            : _swipeRed)
                                        .withValues(
                                          alpha: dragProgress.clamp(0.0, 1.0),
                                        ),
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              swipeDirection > 0 ? 'VIEW' : 'SKIP',
                              style: TextStyle(
                                color:
                                    (swipeDirection > 0
                                            ? _swipeGreen
                                            : _swipeRed)
                                        .withValues(
                                          alpha: dragProgress.clamp(0.0, 1.0),
                                        ),
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          (data['title'] ?? 'Untitled item').toString(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _dark,
                            fontSize: 21,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatPrice(price),
                        style: const TextStyle(
                          color: _navPurple,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description.isEmpty
                        ? 'A limited-time find on Swapz.'
                        : description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _grey,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if ((data['condition'] ?? '').toString().isNotEmpty) ...[
                        const Icon(Icons.sell_outlined, size: 15, color: _grey),
                        const SizedBox(width: 5),
                        Text(
                          data['condition'].toString(),
                          style: const TextStyle(
                            color: _grey,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 14),
                      ],
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: _grey,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          (data['location'] ?? 'Local pickup').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: _grey, fontSize: 13),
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
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF1EFF5),
      child: const Center(
        child: Icon(Icons.image_outlined, size: 54, color: _grey),
      ),
    );
  }
}

class _SwipeButton extends StatelessWidget {
  const _SwipeButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.large = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 62.0 : 52.0;
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 5,
      shadowColor: color.withValues(alpha: 0.18),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: large ? 29 : 25, color: color),
        ),
      ),
    );
  }
}
