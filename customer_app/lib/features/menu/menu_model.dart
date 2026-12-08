import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Category(id: doc.id, name: d['name'] ?? '');
  }
}

class Menu {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final int price;
  final String imageUrl;
  final bool isAvailable;
  final int minOrder;

  Menu({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.isAvailable,
    required this.minOrder,
  });

  factory Menu.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Menu(
      id: doc.id,
      categoryId: d['categoryId'] ?? '',
      name: d['name'] ?? '',
      description: d['description'] ?? '',
      price: (d['price'] as num?)?.toInt() ?? 0,
      imageUrl: _pilihFoto(d['imageUrl'] ?? '', d['name'] ?? ''),
      isAvailable: d['isAvailable'] ?? false,
      minOrder: (d['minOrder'] as num?)?.toInt() ?? 1,
    );
  }

  /// Kalau admin mengisi link foto, link itu yang dipakai. Kalau kosong, foto
  /// diambil dari assets sesuai nama menu.
  /// Contoh: "Es Teh Manis" -> assets/images/es_teh_manis.jpg
  static String _pilihFoto(String url, String name) {
    if (url.trim().isNotEmpty) return url.trim();
    final file = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return file.isEmpty ? '' : 'assets/images/$file.jpg';
  }
}