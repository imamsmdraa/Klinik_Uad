import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/demo_account.dart';
import '../../../../providers/app_providers.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_shadows.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_cards.dart';
import '../../../../shared/widgets/app_dialogs.dart';
import '../../../../shared/widgets/status_badge.dart';
import 'digital_medical_card_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  void _showSwitchDemoSheet(BuildContext context, WidgetRef ref) {
    final accounts = ref.read(demoAuthRepositoryProvider).accounts;
    final activeUser = ref.read(currentUserProvider);

    AppBottomSheet.show(
      context: context,
      title: 'Ganti Akun Demo',
      subtitle: 'Beralih cepat antar profil demo Klinik UAD',
      content: Column(
        children: [
          for (final account in accounts) ...[
            _DemoSwitchTile(
              account: account,
              isActive: account.id == activeUser.id,
              onTap: () {
                ref.read(currentUserProvider.notifier).state = account;
                Navigator.pop(context);
                AppSnackBar.showSuccess(
                  context,
                  'Beralih ke akun ${account.fullName} (${account.roleLabel})',
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  void _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    DemoAccount user,
  ) {
    final nameCtrl = TextEditingController(text: user.fullName);
    final unitCtrl = TextEditingController(text: user.facultyOrUnit);
    final bloodCtrl = TextEditingController(text: user.bloodType);
    final heightCtrl = TextEditingController(text: '${user.heightCm}');
    final weightCtrl = TextEditingController(text: '${user.weightKg}');
    final allergyCtrl = TextEditingController(text: user.allergies);
    final emergencyNameCtrl = TextEditingController(
      text: user.emergencyContactName,
    );
    final emergencyPhoneCtrl = TextEditingController(
      text: user.emergencyContactPhone,
    );

    AppBottomSheet.show(
      context: context,
      title: 'Perbarui Profil Medis',
      subtitle: user.isFirebaseAccount
          ? 'Perubahan otomatis tersimpan ke Cloud Firestore'
          : 'Perubahan tersimpan pada sesi demo saat ini',
      content: Column(
        children: [
          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Nama Lengkap'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: unitCtrl,
            decoration: const InputDecoration(labelText: 'Fakultas / Unit'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: bloodCtrl,
                  decoration: const InputDecoration(labelText: 'Gol. Darah'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: heightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tinggi (cm)'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: weightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Berat (kg)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: allergyCtrl,
            decoration: const InputDecoration(
              labelText: 'Alergi Obat & Makanan',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: emergencyNameCtrl,
            decoration: const InputDecoration(labelText: 'Nama Kontak Darurat'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: emergencyPhoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Nomor Kontak Darurat',
            ),
          ),
        ],
      ),
      action: AppPrimaryButton(
        text: 'Simpan Perubahan',
        icon: Icons.cloud_done_rounded,
        width: double.infinity,
        onPressed: () async {
          final newName = nameCtrl.text.trim().isEmpty
              ? user.fullName
              : nameCtrl.text.trim();
          final parts = newName
              .split(RegExp(r'\s+'))
              .where((p) => p.isNotEmpty)
              .toList();
          final newFirst = parts.isEmpty ? user.firstName : parts.first;
          final newInitials = parts.length >= 2
              ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
              : (newName.length >= 2
                    ? newName.substring(0, 2).toUpperCase()
                    : user.initials);

          final newHeight = int.tryParse(heightCtrl.text.trim()) ?? user.heightCm;
          final newWeight = int.tryParse(weightCtrl.text.trim()) ?? user.weightKg;
          final heightM = (newHeight > 0 ? newHeight : 170) / 100.0;
          final bmi = double.parse(
            (newWeight / (heightM * heightM)).toStringAsFixed(1),
          );
          final bmiBadge = bmi < 18.5
              ? 'Kurang'
              : (bmi <= 24.9 ? 'Normal' : 'Berlebih');
          final bmiCategory = bmi < 18.5
              ? 'Kategori: Berat Badan di Bawah Ideal'
              : (bmi <= 24.9
                    ? 'Kategori: Berat Badan Ideal & Sehat'
                    : 'Kategori: Pemantauan Berat Badan');

          final updated = user.copyWith(
            fullName: newName,
            firstName: newFirst,
            initials: newInitials,
            facultyOrUnit: unitCtrl.text.trim().isEmpty
                ? user.facultyOrUnit
                : unitCtrl.text.trim(),
            bloodType: bloodCtrl.text.trim().isEmpty
                ? user.bloodType
                : bloodCtrl.text.trim().toUpperCase(),
            heightCm: newHeight,
            weightKg: newWeight,
            bmiValue: bmi,
            bmiBadge: bmiBadge,
            bmiCategory: bmiCategory,
            allergies: allergyCtrl.text.trim().isEmpty
                ? user.allergies
                : allergyCtrl.text.trim(),
            emergencyContactName: emergencyNameCtrl.text.trim().isEmpty
                ? user.emergencyContactName
                : emergencyNameCtrl.text.trim(),
            emergencyContactPhone: emergencyPhoneCtrl.text.trim().isEmpty
                ? user.emergencyContactPhone
                : emergencyPhoneCtrl.text.trim(),
          );

          try {
            final saved = await ref
                .read(firebaseClinicServiceProvider)
                .saveProfile(updated);
            ref.read(currentUserProvider.notifier).state = saved;
            if (context.mounted) {
              Navigator.pop(context);
              AppSnackBar.showSuccess(
                context,
                saved.isFirebaseAccount
                    ? 'Profil medis berhasil disimpan ke Cloud Firestore'
                    : 'Profil medis berhasil diperbarui',
              );
            }
          } catch (_) {
            if (context.mounted) {
              AppSnackBar.showError(
                context,
                'Gagal menyimpan profil ke Cloud Firestore. Coba lagi.',
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil & Kesehatan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profil Medis',
            onPressed: () => _showEditProfileSheet(context, ref, user),
          ),
          IconButton(
            icon: const Icon(Icons.switch_account_rounded),
            tooltip: 'Ganti Akun Demo',
            onPressed: () => _showSwitchDemoSheet(context, ref),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          children: [
            // Rich Emerald User Hero Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A3325),
                    Color(0xFF145E3E),
                    Color(0xFF1F7A4D),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppShadows.primaryGlow,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF86EFAC),
                                width: 2.2,
                              ),
                            ),
                            child: CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Text(
                                user.initials,
                                style: const TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: const Color(0xFF22C55E),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF0D4430),
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.fullName,
                              style: const TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${user.identityNumber} · ${user.roleLabel}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFFD5F3E3),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(32),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.white.withAlpha(45),
                                    ),
                                  ),
                                  child: Text(
                                    user.facultyOrUnit,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: user.isFirebaseAccount
                                        ? const Color(0xFF22C55E).withAlpha(65)
                                        : Colors.white.withAlpha(24),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        user.isFirebaseAccount
                                            ? Icons.cloud_done_rounded
                                            : Icons.offline_bolt_rounded,
                                        size: 11,
                                        color: const Color(0xFFD5F3E3),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        user.isFirebaseAccount
                                            ? 'Firebase Cloud'
                                            : 'Mode Demo',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Digital Card White Action Pill
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const DigitalMedicalCardPage(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.qr_code_2_rounded,
                              color: AppColors.primaryDark,
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Buka Kartu Pasien Digital (Kode QR)',
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColors.primary,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Health Biometrics Row (Blood, Height, Weight, BMI)
            const SectionHeader(title: 'Parameter Fisik & Medis'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _BiometricItem(
                    label: 'Gol. Darah',
                    value: user.bloodType,
                    unit: user.rhesusLabel,
                    color: AppColors.danger,
                    icon: Icons.water_drop_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BiometricItem(
                    label: 'Tinggi Badan',
                    value: '${user.heightCm}',
                    unit: 'cm',
                    color: AppColors.primary,
                    icon: Icons.height_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BiometricItem(
                    label: 'Berat Badan',
                    value: '${user.weightKg}',
                    unit: 'kg',
                    color: AppColors.accent,
                    icon: Icons.monitor_weight_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // BMI Status Card
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.accessibility_new_rounded,
                      color: AppColors.success,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Indeks Massa Tubuh (IMT): ',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              user.bmiValue.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.bmiCategory,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(label: user.bmiBadge, type: BadgeType.success),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Allergy & Medical Notes Card
            const SectionHeader(title: 'Riwayat Kesehatan & Alergi'),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.warning_amber_rounded,
                    iconColor: AppColors.warning,
                    title: 'Alergi Obat & Makanan',
                    value: user.allergies,
                  ),
                  const Divider(color: AppColors.border, height: 20),
                  _InfoRow(
                    icon: Icons.history_edu_rounded,
                    iconColor: AppColors.info,
                    title: 'Riwayat Penyakit Kronis',
                    value: user.chronicConditions,
                  ),
                  const Divider(color: AppColors.border, height: 20),
                  _InfoRow(
                    icon: Icons.medical_services_outlined,
                    iconColor: AppColors.primary,
                    title: 'Vaksinasi Terakhir',
                    value: user.lastVaccination,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Emergency Contact Card
            const SectionHeader(title: 'Kontak Darurat'),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.dangerContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.phone_in_talk_rounded,
                      color: AppColors.danger,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.emergencyContactName,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${user.emergencyContactPhone} · Terverifikasi',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppTonalButton(
                    text: 'Hubungi',
                    color: AppColors.dangerContainer,
                    textColor: AppColors.danger,
                    height: 36,
                    onPressed: () {
                      AppSnackBar.showInfo(
                        context,
                        'Menghubungkan ke ${user.emergencyContactName}...',
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Settings & Demo Switcher
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.edit_note_rounded,
                    title: 'Perbarui Data Profil & Medis',
                    onTap: () => _showEditProfileSheet(context, ref, user),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingsTile(
                    icon: Icons.switch_account_rounded,
                    title: 'Ganti Akun Demo (${user.username})',
                    onTap: () => _showSwitchDemoSheet(context, ref),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingsTile(
                    icon: Icons.lock_outline_rounded,
                    title: 'Keamanan & PIN Rekam Medis',
                    onTap: () {
                      AppSnackBar.showInfo(
                        context,
                        'Pengaturan keamanan rekam medis',
                      );
                    },
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingsTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi Pengingat Obat & Kontrol',
                    onTap: () {
                      AppSnackBar.showInfo(
                        context,
                        'Pengaturan notifikasi pengingat',
                      );
                    },
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _SettingsTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Pusat Bantuan & Kebijakan Klinik',
                    onTap: () {
                      AppSnackBar.showInfo(context, 'Pusat bantuan Klinik UAD');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Logout Button
            AppOutlinedButton(
              text: 'Keluar dari Akun',
              icon: Icons.logout_rounded,
              width: double.infinity,
              height: 48,
              onPressed: () async {
                final confirmed = await AppDialog.showConfirmation(
                  context: context,
                  title: 'Konfirmasi Keluar',
                  message:
                      'Apakah Anda yakin ingin keluar dari akun ${user.fullName}?',
                  confirmLabel: 'Keluar',
                  confirmColor: AppColors.danger,
                  icon: Icons.logout_rounded,
                );
                if (confirmed == true && context.mounted) {
                  await ref.read(firebaseClinicServiceProvider).signOut();
                  ref.read(appointmentsProvider.notifier).state = const [];
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/intro',
                      (_) => false,
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _DemoSwitchTile extends StatelessWidget {
  const _DemoSwitchTile({
    required this.account,
    required this.isActive,
    required this.onTap,
  });

  final DemoAccount account;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryContainer : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.border,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Color(account.badgeColorValue).withAlpha(30),
              child: Text(
                account.initials,
                style: TextStyle(
                  color: Color(account.badgeColorValue),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.fullName,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${account.roleLabel} · ${account.username}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _BiometricItem extends StatelessWidget {
  const _BiometricItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, color.withAlpha(14)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(42)),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withAlpha(24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryDark, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: AppColors.textTertiary,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
    );
  }
}
