import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';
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

  void _showAll() {
    _search.clear();
    setState(() {
      _query = '';
      _selectedCategoryId = null;
    });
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

  void _showNotifications() {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('Belum ada notifikasi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1300),
            // Satu StreamBuilder untuk seluruh halaman, supaya jumlah menu per
            // kategori dan daftar menu memakai data yang sama.
            child: StreamBuilder<List<Menu>>(
              stream: _menus,
              builder: (context, snap) {
                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: _TopBar(
                          profile: _profile,
                          firstName: _firstName,
                          search: _search,
                          showClear: _query.isNotEmpty,
                          onQueryChanged: (v) =>
                              setState(() => _query = v.trim().toLowerCase()),
                          onClear: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                          onBell: _showNotifications,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: _HeroBanner(onOrder: _scrollToMenu),
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                        child: _FeatureRow(),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Container(
                        key: _menuSectionKey,
                        child: _buildCategoryPills(snap.data ?? const []),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Menu Pilihan',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: kTextDark,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _showAll,
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(Icons.arrow_forward, size: 18),
                              label: const Text('Lihat semua'),
                            ),
                          ],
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

  Widget _buildCategoryPills(List<Menu> allMenus) {
    return StreamBuilder<List<Category>>(
      stream: _categories,
      builder: (context, snap) {
        final categories = snap.data ?? [];
        return SizedBox(
          height: 66,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            children: [
              _CategoryPill(
                icon: Icons.grid_view_rounded,
                label: 'Semua',
                selected: _selectedCategoryId == null,
                onTap: () => setState(() => _selectedCategoryId = null),
              ),
              for (final c in categories)
                _CategoryPill(
                  icon: _iconForCategory(c.name),
                  label: c.name,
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
    if (n.contains('nasi') || n.contains('makan')) {
      return Icons.rice_bowl_outlined;
    }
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
        final columns = math.max(2, (available / 190).floor());
        const spacing = 14.0;
        final cardWidth = (available - spacing * (columns - 1)) / columns;
        final extent = cardWidth / 1.3 + 100;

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
// Bar atas: sapaan, pencarian, lonceng, keranjang
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  final Stream<UserProfile?> profile;
  final String Function(UserProfile?) firstName;
  final TextEditingController search;
  final bool showClear;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;
  final VoidCallback onBell;

  const _TopBar({
    required this.profile,
    required this.firstName,
    required this.search,
    required this.showClear,
    required this.onQueryChanged,
    required this.onClear,
    required this.onBell,
  });

  @override
  Widget build(BuildContext context) {
    final greeting = StreamBuilder<UserProfile?>(
      stream: profile,
      builder: (context, snap) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'Halo, ${firstName(snap.data)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: kTextDark,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.waving_hand,
                  size: 22,
                  color: Color(0xFFF5B83D),
                ),
              ],
            ),
            const Text(
              'Mau pesan menu apa hari ini?',
              style: TextStyle(color: kTextMuted, fontSize: 13.5),
            ),
          ],
        );
      },
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconBox(
          child: IconButton(
            tooltip: 'Notifikasi',
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: onBell,
          ),
        ),
        const SizedBox(width: 12),
        const _IconBox(child: CartButton()),
      ],
    );

    final searchField = _SearchField(
      controller: search,
      showClear: showClear,
      onChanged: onQueryChanged,
      onClear: onClear,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 820) {
          return Row(
            children: [
              Expanded(child: greeting),
              const SizedBox(width: 16),
              SizedBox(width: 400, child: searchField),
              const SizedBox(width: 16),
              actions,
            ],
          );
        }
        return Column(
          children: [
            Row(children: [Expanded(child: greeting), actions]),
            const SizedBox(height: 12),
            searchField,
          ],
        );
      },
    );
  }
}

/// Kotak putih membulat untuk tombol ikon di bar atas.
class _IconBox extends StatelessWidget {
  final Widget child;

  const _IconBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: kPrimaryDark.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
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
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color),
        );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: kPrimaryDark.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
          fillColor: Colors.white.withValues(alpha: 0.92),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          border: border(Colors.white),
          enabledBorder: border(Colors.white),
          focusedBorder: border(kPrimary),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Banner biru dengan foto dari assets
// ---------------------------------------------------------------------------

class _HeroBanner extends StatelessWidget {
  final VoidCallback onOrder;

  const _HeroBanner({required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;

        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 15, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'Pre-order · Antar ke alamatmu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              kTagline,
              style: TextStyle(
                color: Colors.white,
                fontSize: wide ? 38 : 27,
                height: 1.12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              kHeroSubtitle,
              style: TextStyle(color: Colors.white, height: 1.4, fontSize: 14.5),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onOrder,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: kPrimaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Lihat Menu'),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ],
        );

        // Foto banner. Ganti file di assets (lihat kBannerAsset di brand.dart).
        final image = Image.asset(
          kBannerAsset,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          errorBuilder: (context, error, stackTrace) =>
              const _BannerImageFallback(),
        );

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [kPrimaryDark, kPrimary, kPrimaryLight],
            ),
            boxShadow: [
              BoxShadow(
                color: kPrimaryDark.withValues(alpha: 0.30),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -60,
                top: -80,
                child: _Circle(
                  size: 220,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              Positioned(
                left: -40,
                bottom: -90,
                child: _Circle(
                  size: 190,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              const Positioned(
                right: 40,
                top: 20,
                child: Icon(Icons.auto_awesome, color: Colors.white54, size: 22),
              ),
              const Positioned(
                right: 18,
                bottom: 30,
                child: Icon(Icons.auto_awesome, color: Colors.white38, size: 16),
              ),
              if (wide)
                SizedBox(
                  height: 260,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 11,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 20, 8, 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: text,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 10,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 14, 24, 14),
                          child: image,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: text,
                      ),
                    ),
                    SizedBox(
                      height: 170,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                        child: image,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Tampil kalau file foto banner belum ada di assets.
class _BannerImageFallback extends StatelessWidget {
  const _BannerImageFallback();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.ramen_dining, size: 76, color: Colors.white),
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
// Empat keunggulan
// ---------------------------------------------------------------------------

class _FeatureRow extends StatelessWidget {
  const _FeatureRow();

  static const List<(IconData, String, String)> _items = [
    (
      Icons.calendar_month_outlined,
      'Jadwal Fleksibel',
      'Atur waktu kirim sesuai kebutuhanmu',
    ),
    (
      Icons.verified_user_outlined,
      'Kualitas Terjamin',
      'Bahan segar, masakan higienis & rumahan',
    ),
    (
      Icons.delivery_dining_outlined,
      'Antar Tepat Waktu',
      'Pengiriman sesuai jadwal yang dipilih',
    ),
    (
      Icons.headset_mic_outlined,
      'Siap Membantu',
      'Chat langsung dengan penjual',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        final compact = constraints.maxWidth < 560;
        const gap = 12.0;
        final itemWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in _items)
              SizedBox(
                width: itemWidth,
                child: _FeatureCard(
                  vertical: compact,
                  icon: item.$1,
                  title: item.$2,
                  text: item.$3,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final bool vertical;
  final IconData icon;
  final String title;
  final String text;

  const _FeatureCard({
    required this.vertical,
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: kPrimary, size: vertical ? 28 : 32);

    final titleText = Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 14,
        color: kTextDark,
      ),
    );

    final bodyText = Text(
      text,
      style: const TextStyle(color: kTextMuted, fontSize: 12, height: 1.3),
    );

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                iconWidget,
                const SizedBox(height: 8),
                titleText,
                const SizedBox(height: 2),
                bodyText,
              ],
            )
          : Row(
              children: [
                iconWidget,
                const SizedBox(width: 12),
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

// ---------------------------------------------------------------------------
// Pil kategori
// ---------------------------------------------------------------------------

class _CategoryPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: kPrimaryDark.withValues(alpha: selected ? 0.28 : 0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: selected ? kPrimaryDark : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(30),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? Colors.white : kPrimaryDark,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : kTextDark,
                    ),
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