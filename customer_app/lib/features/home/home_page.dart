import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';
import '../../core/constants.dart';
import '../../shared/app_widgets.dart';
import '../account/profile_service.dart';
import '../cart/cart_button.dart';
import '../cart/cart_page.dart';
import '../cart/cart_service.dart';
import '../menu/menu_card.dart';
import '../menu/menu_detail_page.dart';
import '../menu/menu_model.dart';
import '../menu/menu_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MenuService _service = MenuService();
  final TextEditingController _search = TextEditingController();
  final GlobalKey _menuSectionKey = GlobalKey();

  late final Stream<List<Category>> _categories;
  late final Stream<List<Menu>> _menus;
  late final Stream<UserProfile?> _profile;

  String? _selectedCategoryId; // null = semua kategori
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categories = _service.categories();
    _menus = _service.menus();
    _profile = ProfileService().profile();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _firstName(UserProfile? p) {
    final name = (p?.name ?? '').trim();
    if (name.isEmpty) return 'Pelanggan';
    return name.split(' ').first;
  }

  void _scrollToMenu() {
    final ctx = _menuSectionKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  bool _matches(Menu m) {
    if (_selectedCategoryId != null && m.categoryId != _selectedCategoryId) {
      return false;
    }
    if (_query.isEmpty) return true;
    return m.name.toLowerCase().contains(_query) ||
        m.description.toLowerCase().contains(_query);
  }

  void _quickAdd(Menu menu) {
    final qty = menu.minOrder < 1 ? 1 : menu.minOrder;
    CartService.instance.add(menu, qty);

    // Notifikasi diangkat di atas bar keranjang supaya tidak saling menutupi.
    final width = MediaQuery.sizeOf(context).width;
    final side = width > 700 ? (width - 520) / 2 : 16.0;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        margin: EdgeInsets.fromLTRB(side, 0, side, 92),
        content: Text('${menu.name} ($qty porsi) masuk keranjang'),
        action: SnackBarAction(
          label: 'Lihat',
          textColor: kAccentLight,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartPage()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 20,
        title: StreamBuilder<UserProfile?>(
          stream: _profile,
          builder: (context, snap) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Halo, ${_firstName(snap.data)}'),
                const Text(
                  'Mau pesan apa hari ini?',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: kTextMuted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            );
          },
        ),
        actions: const [CartButton(), SizedBox(width: 8)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: _HeroBanner(onOrder: _scrollToMenu),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _HowToOrder(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  key: _menuSectionKey,
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
                  child: const SectionHeader(
                    title: 'Menu Kami',
                    subtitle: 'Pilih makanan favoritmu, atur jadwal saat checkout',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    controller: _search,
                    onChanged: (v) =>
                        setState(() => _query = v.trim().toLowerCase()),
                    decoration: appInputDecoration(
                      hint: 'Cari menu favoritmu…',
                      icon: Icons.search,
                      suffix: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildCategoryFilter()),
              _buildMenuGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return StreamBuilder<List<Category>>(
      stream: _categories,
      builder: (context, snap) {
        final categories = snap.data ?? [];
        return SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Semua'),
                  showCheckmark: false,
                  selected: _selectedCategoryId == null,
                  onSelected: (_) => setState(() => _selectedCategoryId = null),
                ),
              ),
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c.name),
                    showCheckmark: false,
                    selected: _selectedCategoryId == c.id,
                    onSelected: (_) =>
                        setState(() => _selectedCategoryId = c.id),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuGrid() {
    return StreamBuilder<List<Menu>>(
      stream: _menus,
      builder: (context, snap) {
        if (snap.hasError) {
          return SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'Gagal memuat menu',
              message: '${snap.error}',
            ),
          );
        }
        if (!snap.hasData) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final menus = snap.data!.where(_matches).toList();
        if (menus.isEmpty) {
          return const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search_off,
              title: 'Menu tidak ditemukan',
              message: 'Coba kata kunci lain atau pilih kategori yang berbeda.',
            ),
          );
        }

        return SliverLayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.crossAxisExtent - 32;
            final columns = math.max(2, (available / 230).floor());
            const spacing = 14.0;
            final cardWidth = (available - spacing * (columns - 1)) / columns;
            final extent = cardWidth / 1.15 + 138;

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: spacing,
                  crossAxisSpacing: spacing,
                  mainAxisExtent: extent,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => MenuCard(
                    menu: menus[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MenuDetailPage(menu: menus[i]),
                      ),
                    ),
                    onQuickAdd: () => _quickAdd(menus[i]),
                  ),
                  childCount: menus.length,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Banner utama di bagian atas beranda.
class _HeroBanner extends StatelessWidget {
  final VoidCallback onOrder;

  const _HeroBanner({required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Container inilah yang memotong lingkaran dekorasi mengikuti sudut membulat.
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryDark, kPrimary],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -56,
            top: -56,
            child: _Circle(size: 140, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Positioned(
            right: 20,
            bottom: -68,
            child: _Circle(size: 120, color: kAccent.withValues(alpha: 0.28)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Pre-order · Antar ke alamatmu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                kTagline,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                kHeroSubtitle,
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onOrder,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: kPrimaryDark,
                ),
                icon: const Icon(Icons.restaurant_menu, size: 18),
                label: const Text('Lihat Menu'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;

  const _Circle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Panduan tiga langkah memesan.
class _HowToOrder extends StatelessWidget {
  const _HowToOrder();

  static const List<(IconData, String, String)> _steps = [
    (
      Icons.restaurant_menu,
      'Pilih menu',
      'Tentukan makanan dan jumlah porsinya.',
    ),
    (
      Icons.event_available,
      'Atur jadwal',
      'Pesan minimal H-$kMinDaysAhead sebelum tanggal kirim.',
    ),
    (
      Icons.payments_outlined,
      'Bayar & pantau',
      'Transfer, lalu pantau status pesananmu.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          for (var i = 0; i < _steps.length; i++)
            _StepCard(
              number: i + 1,
              icon: _steps[i].$1,
              title: _steps[i].$2,
              text: _steps[i].$3,
            ),
        ];

        if (constraints.maxWidth > 640) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: cards[i]),
              ],
            ],
          );
        }

        return Column(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              cards[i],
            ],
          ],
        );
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final String text;

  const _StepCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: kSageLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: kPrimaryDark, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number. $title',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(color: kTextMuted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}