import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../../shared/app_widgets.dart';
import '../../shared/menu_image.dart';
import '../../shared/quantity_stepper.dart';
import '../cart/cart_button.dart';
import '../cart/cart_page.dart';
import '../cart/cart_service.dart';
import 'menu_model.dart';

class MenuDetailPage extends StatefulWidget {
  final Menu menu;

  const MenuDetailPage({super.key, required this.menu});

  @override
  State<MenuDetailPage> createState() => _MenuDetailPageState();
}

class _MenuDetailPageState extends State<MenuDetailPage> {
  late int _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.menu.minOrder < 1 ? 1 : widget.menu.minOrder;
  }

  void _addToCart() {
    final menu = widget.menu;
    CartService.instance.add(menu, _quantity);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${menu.name} ($_quantity porsi) masuk keranjang'),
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
    final menu = widget.menu;
    final minQty = menu.minOrder < 1 ? 1 : menu.minOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Menu'),
        actions: const [CartButton(), SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          MenuImage(url: menu.imageUrl),
                          if (!menu.isAvailable)
                            Container(
                              color: Colors.black54,
                              alignment: Alignment.center,
                              child: const Text(
                                'Tidak tersedia',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    menu.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatRupiah(menu.price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: kPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text('/ porsi',
                          style: TextStyle(color: kTextMuted)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                        icon: menu.isAvailable
                            ? Icons.check_circle_outline
                            : Icons.block,
                        label: menu.isAvailable ? 'Tersedia' : 'Tidak tersedia',
                        background: menu.isAvailable ? kSageLight : Colors.black12,
                        foreground:
                            menu.isAvailable ? kPrimaryDark : kTextMuted,
                      ),
                      _InfoChip(
                        icon: Icons.shopping_bag_outlined,
                        label: 'Min. pesan $minQty porsi',
                        background: kAccentLight,
                        foreground: const Color(0xFF7A3E12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Deskripsi'),
                  const SizedBox(height: 8),
                  Text(
                    menu.description.isEmpty
                        ? 'Belum ada deskripsi.'
                        : menu.description,
                    style: const TextStyle(height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    color: kSage50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Info pemesanan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.event_available,
                          text:
                              'Pesan minimal H-$kMinDaysAhead sebelum tanggal kirim.',
                        ),
                        const _InfoRow(
                          icon: Icons.schedule,
                          text: 'Pilih jam pengiriman saat checkout.',
                        ),
                        const _InfoRow(
                          icon: Icons.payments_outlined,
                          text: 'Pembayaran lewat transfer, unggah bukti di aplikasi.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: kBorder)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: menu.isAvailable
                  ? Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: kSage50,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: QuantityStepper(
                            value: _quantity,
                            min: minQty,
                            onChanged: (v) => setState(() => _quantity = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _addToCart,
                            child: Text(
                              'Tambah · ${formatRupiah(menu.price * _quantity)}',
                            ),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: null,
                        child: Text('Menu tidak tersedia'),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: kPrimary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ],
      ),
    );
  }
}