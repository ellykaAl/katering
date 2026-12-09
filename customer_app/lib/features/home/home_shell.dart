import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';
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
/// memakai navigasi samping.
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
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  minWidth: 88,
                  leading: const Padding(
                    padding: EdgeInsets.fromLTRB(0, 20, 0, 16),
                    child: _RailLogo(),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.storefront_outlined),
                      selectedIcon: Icon(Icons.storefront),
                      label: Text('Beranda'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: Text('Pesanan'),
                    ),
                    NavigationRailDestination(
                      icon: _ChatNavIcon(icon: Icons.chat_bubble_outline),
                      selectedIcon: _ChatNavIcon(icon: Icons.chat_bubble),
                      label: Text('Chat'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Akun'),
                    ),
                  ],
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

/// Logo bulat di bagian atas navigasi samping.
class _RailLogo extends StatelessWidget {
  const _RailLogo();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: kAppName,
      child: Container(
        width: 46,
        height: 46,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kPrimaryLight, kPrimaryDark],
          ),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.restaurant, color: Colors.white, size: 24),
      ),
    );
  }
}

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