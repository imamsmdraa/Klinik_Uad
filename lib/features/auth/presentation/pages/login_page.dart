import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/demo_account.dart';
import '../../../../providers/app_providers.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_shadows.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_dialogs.dart';
import '../../../../shared/widgets/clinic_logo.dart';
import '../widgets/auth_field.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _authError;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;
    setState(() => _authError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final identifier = _usernameController.text.trim();
    final password = _passwordController.text;

    // 1. Cek akun demo lokal terlebih dahulu (mendukung username & akun demo cepat)
    final demoAccount = ref
        .read(demoAuthRepositoryProvider)
        .authenticate(identifier, password);
    if (demoAccount != null) {
      ref.read(currentUserProvider.notifier).state = demoAccount;
      ref.read(appointmentsProvider.notifier).state = const [];
      Navigator.pushNamedAndRemoveUntil(
        context,
        demoAccount.isProfileCompleted ? '/' : '/complete-profile',
        (_) => false,
      );
      return;
    }

    // 2. Autentikasi nyata via Firebase Auth bila memakai alamat email
    final firebaseService = ref.read(firebaseClinicServiceProvider);
    if (firebaseService.isAvailable && identifier.contains('@')) {
      setState(() => _isLoading = true);
      final result = await firebaseService.signInWithEmail(
        email: identifier,
        password: password,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result.isSuccess && result.account != null) {
        final account = result.account!;
        ref.read(currentUserProvider.notifier).state = account;
        try {
          final history = await firebaseService.getAppointments(account);
          if (mounted) {
            ref.read(appointmentsProvider.notifier).state = history;
          }
        } catch (_) {
          // Tetap lanjut ke beranda bila riwayat belum bisa dimuat.
        }
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          account.isProfileCompleted ? '/' : '/complete-profile',
          (_) => false,
        );
        return;
      }

      setState(() {
        _authError =
            result.errorMessage ??
            'Nama pengguna/email atau kata sandi salah. Gunakan salah satu Akun Demo di bawah.';
      });
      return;
    }

    setState(() {
      _authError =
          'Nama pengguna/email atau kata sandi salah. Gunakan salah satu Akun Demo di bawah.';
    });
  }

  void _showForgotPasswordSheet() {
    final resetEmailController = TextEditingController(
      text: _usernameController.text.contains('@')
          ? _usernameController.text.trim()
          : '',
    );

    AppBottomSheet.show(
      context: context,
      title: 'Atur Ulang Kata Sandi',
      subtitle:
          'Masukkan email akun Firebase Anda untuk menerima tautan pemulihan',
      content: TextField(
        controller: resetEmailController,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          labelText: 'Alamat Email',
          hintText: 'nama@webmail.uad.ac.id',
          prefixIcon: Icon(Icons.email_outlined),
        ),
      ),
      action: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () async {
            final email = resetEmailController.text.trim();
            if (email.isEmpty || !email.contains('@')) {
              AppSnackBar.showError(context, 'Masukkan alamat email yang valid');
              return;
            }
            final error = await ref
                .read(firebaseClinicServiceProvider)
                .sendPasswordReset(email);
            if (!mounted) return;
            Navigator.pop(context);
            if (error == null) {
              AppSnackBar.showSuccess(
                context,
                'Tautan pengaturan ulang kata sandi telah dikirim ke $email',
              );
            } else {
              AppSnackBar.showError(context, error);
            }
          },
          child: const Text('Kirim Tautan Pemulihan'),
        ),
      ),
    );
  }

  void _applyDemoAccount(DemoAccount account, {bool autoLogin = false}) {
    setState(() {
      _usernameController.text = account.username;
      _passwordController.text = account.password;
      _authError = null;
    });
    if (autoLogin) {
      ref.read(currentUserProvider.notifier).state = account;
      Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
    } else {
      AppSnackBar.showInfo(
        context,
        'Akun demo ${account.fullName} diisi. Tekan tombol Masuk untuk melanjutkan.',
      );
    }
  }

  void _showDemoAccountsSheet() {
    final accounts = ref.read(demoAuthRepositoryProvider).accounts;
    AppBottomSheet.show(
      context: context,
      title: 'Daftar Akun Demo Klinik UAD',
      subtitle: 'Pilih salah satu akun untuk mengisi otomatis atau masuk instan',
      content: Column(
        children: [
          for (final account in accounts) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(
                        account.badgeColorValue,
                      ).withAlpha(28),
                      child: Text(
                        account.initials,
                        style: TextStyle(
                          color: Color(account.badgeColorValue),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  account.fullName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Color(
                                    account.badgeColorValue,
                                  ).withAlpha(24),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  account.roleLabel,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(account.badgeColorValue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Pengguna: ${account.username}  ·  Sandi: ${account.password}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _applyDemoAccount(account, autoLogin: true);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Pilih',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final quickDemos = ref
        .read(demoAuthRepositoryProvider)
        .accounts
        .take(3)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Curved Hero Background
          SizedBox(
            height: screenHeight * 0.34,
            width: double.infinity,
            child: ClipPath(
              clipper: _HeroCurveClipper(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/background/background.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryDark.withAlpha(200),
                          AppColors.primary.withAlpha(140),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Back Button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 8),
              child: IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: 'Kembali',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withAlpha(230),
                  foregroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.all(11),
                ),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
            ),
          ),

          // Scrollable Form Card
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                screenHeight * 0.14,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Column(
                children: [
                  // Elevated Logo Emblem
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.elevated,
                    ),
                    child: const ClinicLogo(
                      size: 64,
                      backgroundColor: Colors.transparent,
                      foregroundColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Main Auth Surface Card
                  Container(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppShadows.card,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(
                            'Selamat Datang!',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  color: AppColors.primaryDark,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Masuk ke akun Klinik UAD Anda',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 22),

                          if (_authError != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: AppColors.dangerContainer,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.danger.withAlpha(80),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.danger,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _authError!,
                                      style: const TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          AuthField(
                            controller: _usernameController,
                            hintText: 'Nama Pengguna atau Email',
                            icon: Icons.person_outline_rounded,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Nama pengguna wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          AuthField(
                            controller: _passwordController,
                            hintText: 'Kata Sandi',
                            icon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _login(),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                            ),
                            validator: (value) =>
                                value == null || value.length < 4
                                ? 'Kata sandi minimal 4 karakter'
                                : null,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) => setState(
                                    () => _rememberMe = value ?? false,
                                  ),
                                  activeColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Ingat saya',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: _showForgotPasswordSheet,
                                child: const Text(
                                  'Lupa Kata Sandi?',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Primary Login Button
                          Container(
                            width: double.infinity,
                            height: 54,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              boxShadow: AppShadows.primaryGlow,
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Masuk',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Quick Demo Account Panel
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withAlpha(150),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                        color: AppColors.primary.withAlpha(45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  color: AppColors.primary,
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Akses Cepat Akun Demo',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: _showDemoAccountsSheet,
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  'Lihat Semua (5)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: quickDemos.map((account) {
                            return InkWell(
                              onTap: () => _applyDemoAccount(account),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Color(
                                        account.badgeColorValue,
                                      ).withAlpha(30),
                                      child: Text(
                                        account.initials,
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: Color(account.badgeColorValue),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      account.username,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Sign Up Prompt
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun?  ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: const Text(
                          'Daftar',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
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

class _HeroCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 36)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 16,
        size.width,
        size.height - 36,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
