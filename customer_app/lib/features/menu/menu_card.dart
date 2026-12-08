import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../../shared/app_widgets.dart';
import '../../shared/menu_image.dart';
import 'menu_model.dart';

/// Kartu menu di beranda: foto, nama, deskripsi, harga, dan tombol tambah cepat.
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
            aspectRatio: 1.15,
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
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatRupiah(menu.price),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: kPrimary,
                          ),
                        ),
                      ),
                      if (menu.isAvailable)
                        Tooltip(
                          message: 'Tambah $minQty porsi ke keranjang',
                          child: Material(
                            color: kPrimary,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onQuickAdd,
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(Icons.add,
                                    size: 20, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Min. $minQty porsi',
                    style: const TextStyle(fontSize: 11.5, color: kTextMuted),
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