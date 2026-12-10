import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../auth_service.dart';
import '../../core/app_theme.dart';
import '../../core/brand.dart';

/// Seberapa buram latar di belakang kartu. Naikkan untuk efek kaca lebih kuat.
const double _kGlassBlur = 20;

/// Seberapa putih kartunya: 0.0 = bening total, 1.0 = putih pekat.
/// Naikkan kalau teks sulit dibaca, turunkan kalau ingin lebih bening.
const double _kGlassOpacity = 0.5;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isRegister = false;
  bool _loading = false;
  bool _obscure = true;
  bool _rememberMe = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = AuthService();
      if (_isRegister) {
        await auth.register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
          rememberMe: _rememberMe,
        );
      } else {
        await auth.login(
          _email.text.trim(),
          _password.text,
          rememberMe: _rememberMe,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _translate(e.code));
    } catch (_) {
      if (mounted) setState(() => _error = 'Terjadi kesalahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _translate(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Coba masuk.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password minimal 6 karakter.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau password salah.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
      default:
        return 'Terjadi kesalahan. Coba lagi.';
    }
  }

  void _setMode(bool register) {
    setState(() {
      _isRegister = register;
      _error = null;
    });
  }

  /// Gaya kolom isian semi-transparan yang serasi dengan kartu kaca.
  InputDecoration _glassDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1.2]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(Colors.white),
      enabledBorder: border(Colors.white.withValues(alpha: 0.9)),
      focusedBorder: border(kPrimary, 1.6),
      errorBorder: border(Colors.red.shade400),
      focusedErrorBorder: border(Colors.red.shade400, 1.6),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold transparan (diatur di tema), jadi gambar latar dari
    // AppBackground tetap terlihat di belakang kartu.
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: _GlassCard(child: _buildContent()),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: _Logo(size: 56)),
        const SizedBox(height: 14),
        Text(
          _isRegister ? 'Daftar' : 'Masuk',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: kTextDark,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _isRegister
              ? 'Buat akun baru untuk mulai memesan makanan.'
              : 'Selamat datang kembali, silakan masuk ke akunmu.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: kTextDark.withValues(alpha: 0.75),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 22),
        Form(
          key: _formKey,
          child: Column(
            children: [
              if (_isRegister) ...[
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: _glassDecoration(
                    label: 'Nama lengkap',
                    icon: Icons.person_outline,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _glassDecoration(
                    label: 'No. telepon / WhatsApp',
                    icon: Icons.phone_outlined,
                  ),
                  validator: (v) => (v == null || v.trim().length < 9)
                      ? 'Nomor telepon tidak valid'
                      : null,
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: _glassDecoration(
                  label: 'Email',
                  icon: Icons.mail_outline,
                ),
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'Email tidak valid' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _loading ? null : _submit(),
                decoration: _glassDecoration(
                  label: 'Password',
                  icon: Icons.lock_outline,
                  suffix: IconButton(
                    tooltip:
                        _obscure ? 'Tampilkan password' : 'Sembunyikan password',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Minimal 6 karakter' : null,
              ),
            ],
          ),
        ),
        // "Ingat saya" hanya berarti di web. Di HP sesi selalu disimpan.
        if (kIsWeb && !_isRegister) ...[
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _loading
                ? null
                : () => setState(() => _rememberMe = !_rememberMe),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: _rememberMe,
                      activeColor: kPrimary,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: _loading
                          ? null
                          : (v) => setState(() => _rememberMe = v ?? true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Ingat saya',
                    style: TextStyle(color: kTextDark, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 18, color: Colors.red.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        _GradientButton(
          label: _isRegister ? 'Daftar Sekarang' : 'Masuk',
          loading: _loading,
          onPressed: _loading ? null : _submit,
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _isRegister ? 'Sudah punya akun? ' : 'Belum punya akun? ',
              style: const TextStyle(color: kTextDark, fontSize: 14),
            ),
            TextButton(
              onPressed: _loading ? null : () => _setMode(!_isRegister),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: kPrimaryDark,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              child: Text(_isRegister ? 'Masuk' : 'Daftar'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Kartu kaca: latar di belakangnya diburamkan, lalu dilapisi putih tipis.
class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);

    // Bayangan ada di lapisan luar karena ClipRRect akan memotongnya.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: kPrimaryDark.withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: _kGlassBlur, sigmaY: _kGlassBlur),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 18),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: _kGlassOpacity),
              borderRadius: radius,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 1.2,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Tombol utama dengan gradasi biru.
class _GradientButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  const _GradientButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(30);

    return Opacity(
      opacity: loading ? 0.85 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [kPrimaryLight, kPrimary, kPrimaryDark],
          ),
          boxShadow: [
            BoxShadow(
              color: kPrimaryDark.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: 50,
              child: Center(
                child: loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final double size;

  const _Logo({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryLight, kPrimaryDark],
        ),
      ),
      child: Icon(Icons.restaurant_menu, color: Colors.white, size: size * 0.5),
    );
  }
}