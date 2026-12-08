import 'package:flutter/material.dart';
import '../../auth_service.dart';
import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../shared/app_widgets.dart';
import '../cart/cart_service.dart';
import 'profile_service.dart';

class AccountPage extends StatefulWidget {
  /// Dipanggil saat pelanggan memilih "Hubungi penjual".
  final VoidCallback onOpenChat;

  const AccountPage({super.key, required this.onOpenChat});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late final Stream<UserProfile?> _profile;

  @override
  void initState() {
    super.initState();
    _profile = ProfileService().profile();
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Isi keranjang yang belum dipesan akan dikosongkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      CartService.instance.clear();
      await AuthService().logout();
    }
  }

  void _showTerms() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ketentuan pemesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _term('Pesan minimal H-$kMinDaysAhead sebelum tanggal pengiriman.'),
            _term('Setiap menu punya minimal jumlah porsi pemesanan.'),
            _term('Pembayaran lewat transfer, lalu unggah bukti pembayaran.'),
            _term('Pesanan diproses setelah pembayaran diverifikasi penjual.'),
            _term('Untuk perubahan atau pembatalan, hubungi penjual lewat chat.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Widget _term(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6, right: 10),
            child: Icon(Icons.circle, size: 6, color: kPrimary),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StreamBuilder<UserProfile?>(
                stream: _profile,
                builder: (context, snap) {
                  final p = snap.data;
                  final name = (p?.name ?? '').trim();
                  final initial =
                      name.isEmpty ? '?' : name.characters.first.toUpperCase();

                  return AppCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: kSageLight,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: kPrimaryDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? 'Pelanggan' : name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (p != null && p.email.isNotEmpty)
                                Text(p.email,
                                    style: const TextStyle(color: kTextMuted)),
                              if (p != null && p.phone.isNotEmpty)
                                Text(p.phone,
                                    style: const TextStyle(color: kTextMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.chat_bubble_outline,
                          color: kPrimary),
                      title: const Text('Hubungi penjual'),
                      subtitle: const Text('Tanya menu, jadwal, atau pesanan'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: widget.onOpenChat,
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info_outline, color: kPrimary),
                      title: const Text('Ketentuan pemesanan'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showTerms,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}