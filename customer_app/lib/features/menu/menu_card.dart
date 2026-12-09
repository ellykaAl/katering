import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../shared/app_widgets.dart';
import '../../shared/menu_image.dart';
import 'menu_model.dart';

/// Kartu menu di beranda: foto, nama, harga, dan tombol tambah cepat.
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
    final available = menu.isAvailable;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MenuImage(url: menu.imageUrl),
                if (!available)
                  Container(
                    color: Colors.black38,
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Tidak tersedia',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: available ? kTextDark : kTextMuted,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Min. $minQty porsi',
                    style: const TextStyle(fontSize: 11.5, color: kTextMuted),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatRupiah(menu.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: available ? kPrimaryDark : kTextMuted,
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Tambah $minQty porsi ke keranjang',
                        child: Material(
                          color: available ? kPrimary : Colors.black12,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: available ? onQuickAdd : null,
                            child: const Padding(
                              padding: EdgeInsets.all(7),
                              child: Icon(
                                Icons.add,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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