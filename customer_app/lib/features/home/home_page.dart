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
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            // Satu StreamBuilder untuk seluruh halaman, supaya jumlah menu per
            // kategori dan daftar menu memakai data yang sama.
            child: StreamBuilder<List<Menu>>(
              stream: _menus,
              builder: (context, snap) {
                final allMenus = snap.data ?? const <Menu>[];

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: _HeroHeader(
                          profile: _profile,
                          firstName: _firstName,
                          search: _search,
                          query: _query,
                          onQueryChanged: (v) =>
                              setState(() => _query = v.trim().toLowerCase()),
                          onClear: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                          onOrder: _scrollToMenu,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 28, 16, 0),
                        child: _HowToOrder(),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        key: _menuSectionKey,
                        padding: const EdgeInsets.fromLTRB(16, 32, 16, 4),
                        child: const SectionHeader(
                          title: 'Kategori',
                          subtitle: 'Pilih jenis hidangan yang kamu cari',
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildCategoryTiles(allMenus)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: const SectionHeader(
                          title: 'Menu Kami',
                          subtitle:
                              'Pilih makanan favoritmu, atur jadwal saat checkout',
                        ),
                      ),
                    ),
                    _buildMenuGrid(snap),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTiles(List<Menu> allMenus) {
    return StreamBuilder<List<Category>>(
      stream: _categories,
      builder: (context, snap) {
        final categories = snap.data ?? [];
        return SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            children: [
              _CategoryTile(
                icon: Icons.grid_view_rounded,
                label: 'Semua',
                count: allMenus.length,
                selected: _selectedCategoryId == null,
                onTap: () => setState(() => _selectedCategoryId = null),
              ),
              for (final c in categories)
                _CategoryTile(
                  icon: _iconForCategory(c.name),
                  label: c.name,
                  count: allMenus.where((m) => m.categoryId == c.id).length,
                  selected: _selectedCategoryId == c.id,
                  onTap: () => setState(() => _selectedCategoryId = c.id),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Ikon kategori dipilih dari kata di namanya. Tambahkan kata lain di sini
  /// kalau kamu punya kategori baru.
  IconData _iconForCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains('minum') || n.contains('drink')) {
      return Icons.local_drink_outlined;
    }
    if (n.contains('nasi')) return Icons.rice_bowl_outlined;
    if (n.contains('snack') || n.contains('kue') || n.contains('camil')) {
      return Icons.bakery_dining_outlined;
    }
    if (n.contains('paket') || n.contains('prasmanan')) {
      return Icons.inventory_2_outlined;
    }
    return Icons.restaurant_menu;
  }

  Widget _buildMenuGrid(AsyncSnapshot<List<Menu>> snap) {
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
        final columns = math.max(2, (available / 220).floor());
        const spacing = 14.0;
        final cardWidth = (available - spacing * (columns - 1)) / columns;
        final extent = cardWidth / 1.2 + 164;

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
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
  }
}

// ---------------------------------------------------------------------------
// Header biru bergelombang + kolom pencarian
// ---------------------------------------------------------------------------

class _HeroHeader extends StatelessWidget {
  final Stream<UserProfile?> profile;
  final String Function(UserProfile?) firstName;
  final TextEditingController search;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;
  final VoidCallback onOrder;

  const _HeroHeader({
    required this.profile,
    required this.firstName,
    required this.search,
    required this.query,
    required this.onQueryChanged,
    required this.onClear,
    required this.onOrder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 560;

        return Stack(
          children: [
            // Ruang 28px di bawah untuk separuh bagian kolom pencarian.
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: ClipPath(
                clipper: _WaveClipper(),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(22, 16, 22, wide ? 78 : 70),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kPrimaryDark, kPrimary, kPrimaryLight],
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        right: -60,
                        top: -70,
                        child: _Circle(
                          size: 170,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      Positioned(
                        right: 90,
                        bottom: -50,
                        child: _Circle(
                          size: 110,
                          color: kAccent.withValues(alpha: 0.30),
                        ),
                      ),
                      if (wide)
                        Positioned(
                          right: 36,
                          top: 40,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.ramen_dining,
                              size: 76,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      _buildContent(context, wide),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 0,
              child: _SearchField(
                controller: search,
                showClear: query.isNotEmpty,
                onChanged: onQueryChanged,
                onClear: onClear,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, bool wide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: StreamBuilder<UserProfile?>(
                stream: profile,
                builder: (context, snap) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${firstName(snap.data)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Mau pesan apa hari ini?',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                    ],
                  );
                },
              ),
            ),
            // Lingkaran putih supaya ikon keranjang terlihat di atas biru.
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const CartButton(),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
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
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 520 : double.infinity),
          child: Text(
            kTagline,
            style: TextStyle(
              color: Colors.white,
              fontSize: wide ? 32 : 25,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 520 : double.infinity),
          child: const Text(
            kHeroSubtitle,
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
        ),
        const SizedBox(height: 16),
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
    );
  }
}

/// Bentuk header: sudut atas membulat, sisi bawah bergelombang.
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const r = 28.0;
    final w = size.width;
    final h = size.height;

    return Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - 34)
      ..quadraticBezierTo(w * 0.75, h + 6, w * 0.5, h - 22)
      ..quadraticBezierTo(w * 0.25, h - 50, 0, h - 16)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final bool showClear;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.showClear,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide(color: color),
        );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: kPrimaryDark.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Cari menu favoritmu…',
          prefixIcon: const Icon(Icons.search, color: kPrimary),
          suffixIcon: showClear
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: border(kBorder),
          enabledBorder: border(kBorder),
          focusedBorder: border(kPrimary),
        ),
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

// ---------------------------------------------------------------------------
// Kartu kategori (ikon + nama + jumlah menu)
// ---------------------------------------------------------------------------

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: 96,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: kPrimaryDark.withValues(alpha: selected ? 0.25 : 0.10),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: selected ? kPrimary : Colors.white,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.22)
                            : kSageLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: selected ? Colors.white : kPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : kTextDark,
                      ),
                    ),
                    Text(
                      '$count menu',
                      style: TextStyle(
                        fontSize: 11,
                        color: selected ? Colors.white70 : kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tiga langkah memesan
// ---------------------------------------------------------------------------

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
        final wide = constraints.maxWidth > 640;

        final cards = [
          for (var i = 0; i < _steps.length; i++)
            _StepCard(
              vertical: wide,
              icon: _steps[i].$1,
              title: _steps[i].$2,
              text: _steps[i].$3,
            ),
        ];

        final header = const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: SectionHeader(
            title: 'Cara Pesan',
            subtitle: 'Tiga langkah mudah untuk memesan',
            centered: true,
          ),
        );

        if (wide) {
          return Column(
            children: [
              header,
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 14),
                      Expanded(child: cards[i]),
                    ],
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            header,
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
  final bool vertical;
  final IconData icon;
  final String title;
  final String text;

  const _StepCard({
    required this.vertical,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      width: vertical ? 60 : 46,
      height: vertical ? 60 : 46,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryLight, kPrimary],
        ),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: vertical ? 30 : 24),
    );

    final titleText = Text(
      title,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 16,
        color: kTextDark,
      ),
    );

    final bodyText = Text(
      text,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
      style: const TextStyle(color: kTextMuted, fontSize: 13, height: 1.35),
    );

    if (vertical) {
      return AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          children: [
            iconBox,
            const SizedBox(height: 12),
            titleText,
            const SizedBox(height: 4),
            bodyText,
          ],
        ),
      );
    }

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          iconBox,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titleText, const SizedBox(height: 2), bodyText],
            ),
          ),
        ],
      ),
    );
  }
}