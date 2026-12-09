import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../account/account_page.dart';
import '../cart/cart_page.dart';
import '../cart/cart_service.dart';
import '../chat/chat_page.dart';
import '../chat/chat_service.dart';
import '../order/orders_page.dart';
import 'home_page.dart';

/// Lebar layar mulai dari mana navigasi pindah dari bawah ke sisi kiri.
const double _kWideBreakpoint = 900;

/// Kerangka utama setelah login: halaman aktif + navigasi.
/// Layar sempit (HP) memakai navigasi bawah, layar lebar (web/tablet)
/// memakai panel navigasi di sisi kiri.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= _kWideBreakpoint;

    final content = Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Beranda tetap hidup supaya pencarian dan filter tidak hilang.
              Offstage(offstage: _index != 0, child: const HomePage()),
              // Tab lain dibuat hanya saat dibuka. Ini penting untuk Chat:
              // pesan dianggap dibaca hanya selama halamannya benar-benar terbuka.
              if (_index == 1) const OrdersPage(),
              if (_index == 2) const ChatPage(),
              if (_index == 3)
                AccountPage(onOpenChat: () => setState(() => _index = 2)),
            ],
          ),
        ),
        if (_index == 0) const _CartBar(),
      ],
    );

    return Scaffold(
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SideBar(
                  selectedIndex: _index,
                  onSelected: (i) => setState(() => _index = i),
                ),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Pesanan',
                ),
                NavigationDestination(
                  icon: _ChatNavIcon(icon: Icons.chat_bubble_outline),
                  selectedIcon: _ChatNavIcon(icon: Icons.chat_bubble),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Akun',
                ),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Panel navigasi kiri (layar lebar)
// ---------------------------------------------------------------------------

class _SideBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _SideBar({required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: Container(
        width: 224,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: kPrimaryDark.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Kartu pre-order disembunyikan kalau layar kurang tinggi.
            final showPromo = constraints.maxHeight > 600;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SideBarLogo(),
                const SizedBox(height: 28),
                _SideBarItem(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: 'Beranda',
                  selected: selectedIndex == 0,
                  onTap: () => onSelected(0),
                ),
                _SideBarItem(
                  icon: Icons.receipt_long_outlined,
                  selectedIcon: Icons.receipt_long,
                  label: 'Pesanan',
                  selected: selectedIndex == 1,
                  onTap: () => onSelected(1),
                ),
                _SideBarItem(
                  icon: Icons.chat_bubble_outline,
                  selectedIcon: Icons.chat_bubble,
                  label: 'Chat',
                  selected: selectedIndex == 2,
                  onTap: () => onSelected(2),
                  trailing: const _UnreadPill(),
                ),
                _SideBarItem(
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person,
                  label: 'Akun',
                  selected: selectedIndex == 3,
                  onTap: () => onSelected(3),
                ),
                const Spacer(),
                if (showPromo) const _PromoCard(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SideBarLogo extends StatelessWidget {
  const _SideBarLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [kPrimaryLight, kPrimaryDark],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.restaurant, color: Colors.white, size: 26),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            kAppName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: kTextDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _SideBarItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SideBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? kSageLight : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(
                  selected ? selectedIcon : icon,
                  size: 24,
                  color: selected ? kPrimaryDark : kTextMuted,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? kPrimaryDark : kTextMuted,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lencana pink berisi jumlah pesan chat yang belum dibaca.
class _UnreadPill extends StatefulWidget {
  const _UnreadPill();

  @override
  State<_UnreadPill> createState() => _UnreadPillState();
}

class _UnreadPillState extends State<_UnreadPill> {
  late final Stream<int> _unread;

  @override
  void initState() {
    super.initState();
    _unread = ChatService.instance.unreadCount();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _unread,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        if (count <= 0) return const SizedBox.shrink();
        return Container(
          constraints: const BoxConstraints(minWidth: 24),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: kAccent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      },
    );
  }
}

/// Kartu pengingat pre-order di bagian bawah panel kiri.
class _PromoCard extends StatelessWidget {
  const _PromoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kSageLight, kSage50],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: const [
              Icon(Icons.room_service_outlined, size: 64, color: kPrimary),
              Positioned(
                right: -22,
                top: -6,
                child: Icon(Icons.auto_awesome, size: 20, color: kPrimaryLight),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Pre-order',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: kPrimaryDark,
            ),
          ),
          const Text(
            'H-$kMinDaysAhead sebelum jadwal kirim',
            style: TextStyle(fontSize: 13.5, color: kTextDark, height: 1.3),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Navigasi bawah (HP) dan bar keranjang
// ---------------------------------------------------------------------------

/// Ikon chat dengan lencana jumlah pesan belum dibaca.
class _ChatNavIcon extends StatefulWidget {
  final IconData icon;

  const _ChatNavIcon({required this.icon});

  @override
  State<_ChatNavIcon> createState() => _ChatNavIconState();
}

class _ChatNavIconState extends State<_ChatNavIcon> {
  late final Stream<int> _unread;

  @override
  void initState() {
    super.initState();
    _unread = ChatService.instance.unreadCount();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _unread,
      builder: (context, snap) {
        final count = snap.data ?? 0;
        return Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: Icon(widget.icon),
        );
      },
    );
  }
}

/// Bar keranjang melayang di atas navigasi, muncul saat keranjang berisi.
class _CartBar extends StatelessWidget {
  const _CartBar();

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        if (cart.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: kPrimaryDark.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: kPrimary,
                  borderRadius: BorderRadius.circular(30),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.shopping_basket_outlined,
                              color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${cart.totalPortions} porsi · ${cart.items.length} menu',
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12.5),
                                ),
                                Text(
                                  formatRupiah(cart.totalAmount),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            'Lihat Keranjang',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}