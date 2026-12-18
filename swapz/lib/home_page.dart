import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login_page.dart';
import 'categories_data.dart';
import 'categories_page.dart';
import 'category_detail_screen.dart';
import 'category_chip.dart';
import 'instant_page.dart';
import 'listing_card.dart';
import 'listing_detail_page.dart';
import 'messages_page.dart';
import 'orders_page.dart';
import 'sell_page.dart';
import 'wishlist_page.dart';

const kPurple = Color.fromARGB(255, 246, 243, 248);
const kOrange = Color(0xFFFF8A00);
const kDark = Color(0xFF16121F);
const kGrey = Color(0xFF6B6B7B);
const kNavPurple = Color.fromARGB(255, 209, 205, 223);

class _CategoryScrollBehavior extends MaterialScrollBehavior {
  const _CategoryScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.mouse,
    PointerDeviceKind.touch,
    PointerDeviceKind.trackpad,
  };
}

class BannerData {
  final String tag;
  final IconData tagIcon;
  final String title;
  final String subtitle;
  final IconData bigIcon;
  final String imageAsset;
  final List<Color> colors;

  const BannerData({
    required this.tag,
    required this.tagIcon,
    required this.title,
    required this.subtitle,
    required this.bigIcon,
    required this.imageAsset,
    required this.colors,
  });
}

const List<BannerData> kBanners = [
  BannerData(
    tag: 'Electronics',
    tagIcon: Icons.smartphone,
    title: 'Smartphones',
    subtitle: 'Buy • Sell • Reuse',
    bigIcon: Icons.phone_iphone,
    imageAsset: 'assets/cat_electronics.png',
    colors: [Color(0xFF7B2FD0), Color(0xFF2B0A55)],
  ),
  BannerData(
    tag: 'Vehicles',
    tagIcon: Icons.directions_car,
    title: 'Cars & Bikes',
    subtitle: 'Find your next ride',
    bigIcon: Icons.directions_car_filled,
    imageAsset: 'assets/cat_vehicles.png',
    colors: [Color(0xFF3A4A66), Color(0xFF151C2C)],
  ),
  BannerData(
    tag: 'Furniture',
    tagIcon: Icons.chair,
    title: 'Home & Living',
    subtitle: 'Pre-loved, still great',
    bigIcon: Icons.weekend,
    imageAsset: 'assets/cat_furniture.png',
    colors: [Color(0xFFFF9A2E), Color(0xFFB85A00)],
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _pageController = PageController(viewportFraction: 0.82);
  final PageController _tabController = PageController();
  int _bannerIndex = 0;
  int _tab = 0;
  int _previousTab = 0;
  String? _selectedCategoryId;

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    _updateTab(index);
    _tabController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  void _updateTab(int index) {
    if (index == _tab) return;
    if (index == 4) _previousTab = _tab;
    setState(() => _tab = index);
  }

  void _returnFromSell() {
    _selectTab(_previousTab);
  }

  // ---------------- Profile sheet (name, email, log out) ----------------
  void _showProfile() {
    final user = FirebaseAuth.instance.currentUser;
    final name = (user?.displayName ?? '').trim();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: Color(0xFFEDE7F9),
                child: Icon(Icons.person, size: 40, color: kPurple),
              ),
              const SizedBox(height: 12),
              Text(
                user == null ? 'Guest' : (name.isEmpty ? 'Swapz user' : name),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: kDark,
                ),
              ),
              if (user?.email != null) ...[
                const SizedBox(height: 4),
                Text(
                  user!.email!,
                  style: const TextStyle(fontSize: 15, color: kGrey),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: Icon(user == null ? Icons.login : Icons.logout),
                  label: Text(
                    user == null ? 'Sign In' : 'Log out',
                    style: const TextStyle(fontSize: 18),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    if (user != null) {
                      await FirebaseAuth.instance.signOut();
                    }
                    if (!mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openMessages() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MessagesPage(
          onSignIn: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const LoginPage()));
          },
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showProfile,
            child: const CircleAvatar(
              radius: 26,
              backgroundColor: Color(0xFFEDE7F9),
              child: Icon(Icons.person, size: 30, color: kPurple),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Swapz',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: kDark,
                  ),
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: kDark),
                    SizedBox(width: 4),
                    Text(
                      'Chennai, Tamil Nadu',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, size: 18),
                  ],
                ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none, size: 32, color: kDark),
              Positioned(
                right: -3,
                top: -4,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE53935),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '2',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          IconButton(
            key: const ValueKey('messages-button'),
            tooltip: 'Messages',
            onPressed: _openMessages,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            icon: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Colors.black,
                BlendMode.srcIn,
              ),
              child: Image.asset(
                'assets/messages_plane_bold.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Banner carousel ----------------
  Widget _bannerCard(BannerData b) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: b.colors,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 16,
            top: 46,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                width: 120,
                height: 120,
                color: Colors.white,
                child: Image.asset(
                  b.imageAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      b.bigIcon,
                      size: 72,
                      color: const Color(0xFF6A35F2),
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0x66000000),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(b.tagIcon, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    b.tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  b.subtitle,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chevron_right, color: kDark, size: 30),
            ),
          ),
        ],
      ),
    );
  }

  Widget _carousel() {
    return Column(
      children: [
        SizedBox(
          height: 215,
          child: PageView.builder(
            controller: _pageController,
            itemCount: kBanners.length,
            onPageChanged: (i) => setState(() => _bannerIndex = i),
            itemBuilder: (context, i) {
              final active = i == _bannerIndex;
              return AnimatedPadding(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: active ? 0 : 20,
                ),
                child: _bannerCard(kBanners[i]),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(kBanners.length, (i) {
            final active = i == _bannerIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: active ? 12 : 10,
              height: active ? 12 : 10,
              decoration: BoxDecoration(
                color: active ? kDark : const Color(0xFFD0CEDB),
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ],
    );
  }

  // ---------------- Search ----------------
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Color(0xFFD8D5E2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 28, color: kDark),
            const SizedBox(width: 12),
            const Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search anything on Swapz...',
                  hintStyle: TextStyle(color: Color(0xFF9A98AE), fontSize: 16),
                  border: InputBorder.none,
                ),
              ),
            ),
            Container(width: 1, height: 28, color: const Color(0xFFC9C6D8)),
            const SizedBox(width: 14),
            const Icon(Icons.tune, size: 28, color: kDark),
          ],
        ),
      ),
    );
  }

  // ---------------- Categories ----------------
  void _openCategory(Category category) {
    setState(() => _selectedCategoryId = category.id);
    Navigator.push(context, CategoryDetailScreen.route(category));
  }

  Widget _categories() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Categories',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoriesPage(),
                    ),
                  );
                },
                child: const Row(
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: kPurple,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 20, color: kPurple),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 110,
          child: ScrollConfiguration(
            behavior: const _CategoryScrollBehavior(),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: kCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final category = kCategories[index];
                return CategoryChip(
                  key: ValueKey(category.id),
                  category: category,
                  selected: _selectedCategoryId == category.id,
                  onTap: () => _openCategory(category),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Explore nearby ----------------
  Widget _exploreNearby() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFEFEDF6)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEDE7F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.location_on_outlined,
                          color: kPurple,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Explore Nearby',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Discover amazing deals around your location.',
                    style: TextStyle(fontSize: 15, color: Color(0xFF7A66B0)),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: kDark,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Explore Now',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0x1A8E5CD6),
                        border: Border.all(color: const Color(0x558E5CD6)),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 26),
                      child: Icon(
                        Icons.location_on,
                        size: 64,
                        color: Color(0xFF8E4FD8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Fresh listings (from Firestore) ----------------
  Widget _listingsMessage(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Icon(Icons.storefront_outlined, size: 44, color: kNavPurple),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: kGrey, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _listings() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fresh listings',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('listings')
                .orderBy('createdAt', descending: true)
                .limit(20)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _listingsMessage(
                  'Could not load listings.\nCheck your internet and the Firestore rules.',
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              // Hide listings whose validity has already ended
              final now = DateTime.now();
              final docs = (snapshot.data?.docs ?? []).where((d) {
                final e = d.data()['expiresAt'];
                if (d.data()['sold'] == true) return false;
                return !(e is Timestamp && e.toDate().isBefore(now));
              }).toList();
              if (docs.isEmpty) {
                return _listingsMessage(
                  'No items yet.\nTap SELL to post the first one!',
                );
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
                itemBuilder: (context, i) =>
                    ListingCard(docId: docs[i].id, data: docs[i].data()),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------- Home tab body ----------------
  Widget _homeBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 150),
      child: Column(
        children: [
          _header(),
          _carousel(),
          const SizedBox(height: 16),
          _searchBar(),
          const SizedBox(height: 22),
          _categories(),
          const SizedBox(height: 14),
          _exploreNearby(),
          const SizedBox(height: 24),
          _listings(),
        ],
      ),
    );
  }

  // ---------------- Bottom bar ----------------
  Widget _navItem(int index, IconData icon, String label) {
    final selected = _tab == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _selectTab(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              icon,
              size: 24,
              color: selected ? Colors.white : kNavPurple,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              color: selected ? kDark : kNavPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Color(0xFFE0DEE8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = (constraints.maxWidth - 56) / 4;
          final centers = [
            itemWidth * 0.5,
            itemWidth * 1.5,
            56 + itemWidth * 2.5,
            56 + itemWidth * 3.5,
          ];
          final underlineCenter = _tab == 4
              ? constraints.maxWidth / 2
              : centers[_tab];
          return Stack(
            children: [
              if (_tab < 4)
                AnimatedPositioned(
                  left: centers[_tab] - 16,
                  top: 6,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: kOrange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(child: _navItem(0, Icons.home_filled, 'Home')),
                  Expanded(child: _navItem(1, Icons.bolt, 'Instant')),
                  const SizedBox(width: 56),
                  Expanded(
                    child: _navItem(2, Icons.favorite_border, 'Wishlist'),
                  ),
                  Expanded(
                    child: _navItem(3, Icons.inventory_2_outlined, 'Orders'),
                  ),
                ],
              ),
              AnimatedPositioned(
                left: underlineCenter - 18,
                bottom: 3,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: const IgnorePointer(
                  child: SizedBox(
                    width: 36,
                    height: 2,
                    child: ColoredBox(color: kOrange),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sellButton() {
    return GestureDetector(
      onTap: () => _selectTab(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: _tab == 4 ? kOrange : kDark,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _tab == 4
                  ? const Color(0x66FF8A00)
                  : const Color(0x668E4FD8),
              blurRadius: 22,
              spreadRadius: 4,
            ),
          ],
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: Colors.white, size: 28),
            Text(
              'SELL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(String name) {
    return Center(
      child: Text(
        '$name screen coming soon',
        style: const TextStyle(fontSize: 18, color: kGrey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final double width = media.width > 430 ? 430 : media.width;

    return PopScope<Object?>(
      canPop: _tab != 4,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _tab == 4) _returnFromSell();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: SizedBox(
            width: width,
            height: media.height,
            child: Container(
              color: Colors.white,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: PageView(
                      controller: _tabController,
                      onPageChanged: _updateTab,
                      children: [
                        SafeArea(bottom: false, child: _homeBody()),
                        const SafeArea(bottom: false, child: InstantPage()),
                        const SafeArea(bottom: false, child: WishlistPage()),
                        const SafeArea(bottom: false, child: OrdersPage()),
                        SellPage(
                          onBack: _returnFromSell,
                          showBottomNavigation: true,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 12,
                    child: _bottomBar(),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 44,
                    child: Center(child: _sellButton()),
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
