import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../shared/app_widgets.dart';
import '../../shared/menu_image.dart';
import 'menu_model.dart';

/// Kartu menu di beranda: foto, nama, deskripsi, harga, dan tombol "Tambah".
class MenuCard extends StatelessWidget {
  final Menu menu;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  const MenuCard({
    super.key,
    required this.menu,
    required this.onTap,
    required this.onQuickAdd,
  });

  @override
  Widget build(BuildContext context) {
    final minQty = menu.minOrder < 1 ? 1 : menu.minOrder;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.2,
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kTextDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    menu.description.isEmpty
                        ? 'Min. pesan $minQty porsi'
                        : menu.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: kTextMuted),
                  ),
                  const Spacer(),
                  Text(
                    formatRupiah(menu.price),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: kPrimary,
                    ),
                  ),
                  Text(
                    'Min. $minQty porsi',
                    style: const TextStyle(fontSize: 11.5, color: kTextMuted),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: Tooltip(
                      message: 'Tambah $minQty porsi ke keranjang',
                      child: FilledButton.tonalIcon(
                        onPressed: menu.isAvailable ? onQuickAdd : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          backgroundColor: kSageLight,
                          foregroundColor: kPrimaryDark,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        icon: const Icon(Icons.add_shopping_cart, size: 17),
                        label: Text(menu.isAvailable ? 'Tambah' : 'Habis'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}