import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../providers/app_providers.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_shadows.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_dialogs.dart';

class CompleteProfilePage extends ConsumerStatefulWidget {
  const CompleteProfilePage({super.key, this.isOnboarding = true});

  /// `true` saat pertama kali melengkapi data setelah daftar/masuk,
  /// `false` saat dibuka dari halaman Profil untuk mengubah data.
  final bool isOnboarding;

  @override
  ConsumerState<CompleteProfilePage> createState() =>
      _CompleteProfilePageState();
}

class _CompleteProfilePageState extends ConsumerState<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _identityController;
  late final TextEditingController _unitController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _allergyController;
  late final TextEditingController _chronicController;
  late final TextEditingController _emergencyNameController;
  late final TextEditingController _emergencyPhoneController;

  late String _selectedRole;
  late String _selectedBloodType;
  bool _isSaving = false;

  static const _roles = [
    'Mahasiswa Aktif',
    'Dosen Tetap',
    'Tendik / Staf UAD',
    'Pasien Umum',
  ];

  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user.fullName);
    _identityController = TextEditingController(
      text: user.identityNumber.startsWith('ID: UAD-')
          ? ''
          : user.identityNumber,
    );
    _unitController = TextEditingController(
      text: user.facultyOrUnit == 'Sivitas Akademika UAD'
          ? ''
          : user.facultyOrUnit,
    );
    _heightController = TextEditingController(
      text: user.heightCm > 0 ? '${user.heightCm}' : '',
    );
    _weightController = TextEditingController(
      text: user.weightKg > 0 ? '${user.weightKg}' : '',
    );
    _allergyController = TextEditingController(
      text: user.allergies == 'Belum ada catatan alergi' ? '' : user.allergies,
    );
    _chronicController = TextEditingController(
      text: user.chronicConditions == 'Tidak ada catatan penyakit kronis aktif'
          ? ''
          : user.chronicConditions,
    );
    _emergencyNameController = TextEditingController(
      text: user.emergencyContactName == 'Belum diatur'
          ? ''
          : user.emergencyContactName,
    );
    _emergencyPhoneController = TextEditingController(
      text: user.emergencyContactPhone == '-' ? '' : user.emergencyContactPhone,
    );

    _selectedRole = _roles.contains(user.roleLabel)
        ? user.roleLabel
        : _roles.first;
    _selectedBloodType = _bloodTypes.contains(user.bloodType)
        ? user.bloodType
        : '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    _unitController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _allergyController.dispose();
    _chronicController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  double? get _previewBmi {
    final h = int.tryParse(_heightController.text.trim()) ?? 0;
    final w = int.tryParse(_weightController.text.trim()) ?? 0;
    if (h < 50 || h > 250 || w < 15 || w > 300) return null;
    final heightM = h / 100.0;
    return double.parse((w / (heightM * heightM)).toStringAsFixed(1));
  }

  (String badge, String category, Color color) _bmiMeta(double bmi) {
    if (bmi < 18.5) {
      return (
        'Kurang',
        'Kategori: Berat Badan di Bawah Ideal',
        AppColors.warning,
      );
    }
    if (bmi <= 24.9) {
      return ('Normal', 'Kategori: Berat Badan Ideal & Sehat', AppColors.success);
    }
    if (bmi <= 29.9) {
      return (
        'Berlebih',
        'Kategori: Kelebihan Berat Badan Ringan',
        AppColors.warning,
      );
    }
    return ('Obesitas', 'Kategori: Perlu Konsultasi Gizi', AppColors.danger);
  }

  String _rhesusFor(String bloodType) {
    if (bloodType.endsWith('+')) return 'Rhesus Positif';
    if (bloodType.endsWith('-')) return 'Rhesus Negatif';
    return 'Belum diisi';
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedBloodType.isEmpty) {
      AppSnackBar.showError(context, 'Silakan pilih golongan darah Anda');
      return;
    }

    final user = ref.read(currentUserProvider);
    final newName = _nameController.text.trim().isEmpty
        ? user.fullName
        : _nameController.text.trim();
    final parts = newName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    final firstName = parts.isEmpty ? user.firstName : parts.first;
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : (newName.length >= 2
              ? newName.substring(0, 2).toUpperCase()
              : user.initials);

    final height = int.parse(_heightController.text.trim());
    final weight = int.parse(_weightController.text.trim());
    final heightM = height / 100.0;
    final bmi = double.parse((weight / (heightM * heightM)).toStringAsFixed(1));
    final (bmiBadge, bmiCategory, _) = _bmiMeta(bmi);

    final identityText = _identityController.text.trim();
    final unitText = _unitController.text.trim();
    final allergyText = _allergyController.text.trim();
    final chronicText = _chronicController.text.trim();
    final emergencyNameText = _emergencyNameController.text.trim();
    final emergencyPhoneText = _emergencyPhoneController.text.trim();

    final updated = user.copyWith(
      fullName: newName,
      firstName: firstName,
      initials: initials,
      roleLabel: _selectedRole,
      identityNumber: identityText.isEmpty ? user.identityNumber : identityText,
      facultyOrUnit: unitText.isEmpty ? 'Sivitas Akademika UAD' : unitText,
      bloodType: _selectedBloodType,
      rhesusLabel: _rhesusFor(_selectedBloodType),
      heightCm: height,
      weightKg: weight,
      bmiValue: bmi,
      bmiBadge: bmiBadge,
      bmiCategory: bmiCategory,
      allergies: allergyText.isEmpty ? 'Belum ada catatan alergi' : allergyText,
      chronicConditions: chronicText.isEmpty
          ? 'Tidak ada catatan penyakit kronis aktif'
          : chronicText,
      emergencyContactName: emergencyNameText.isEmpty
          ? 'Belum diatur'
          : emergencyNameText,
      emergencyContactPhone: emergencyPhoneText.isEmpty
          ? '-'
          : emergencyPhoneText,
      isProfileCompleted: true,
    );

    setState(() => _isSaving = true);
    try {
      final saved = await ref
          .read(firebaseClinicServiceProvider)
          .saveProfile(updated);
      if (!saved.isFirebaseAccount) {
        ref.read(demoAuthRepositoryProvider).updateAccount(saved);
      }
      ref.read(currentUserProvider.notifier).state = saved;

      if (!mounted) return;
      AppSnackBar.showSuccess(
        context,
        saved.isFirebaseAccount
            ? 'Data diri & medis berhasil disimpan ke Cloud Firestore'
            : 'Data diri & medis berhasil disimpan',
      );

      if (widget.isOnboarding) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
      } else {
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.showError(
          context,
          'Gagal menyimpan data ke Cloud Firestore. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _skipForNow() {
    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final bmi = _previewBmi;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF072D20),
                    Color(0xFF145E3E),
                    Color(0xFF1F7A4D),
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!widget.isOnboarding)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withAlpha(32),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                            ),
                          ),
                        )
                      else
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _isSaving ? null : _skipForNow,
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withAlpha(28),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text(
                              'Lewati',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(34),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.health_and_safety_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.isOnboarding
                                      ? 'Lengkapi Data Diri'
                                      : 'Ubah Data Diri & Medis',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'Isi parameter fisik Anda agar layanan Klinik UAD lebih akurat.',
                                  style: TextStyle(
                                    color: Color(0xFFD5F3E3),
                                    fontSize: 12,
                                    height: 1.35,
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
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverToBoxAdapter(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bagian 1: Identitas
                    _FormSectionCard(
                      title: '1. Identitas Sivitas',
                      icon: Icons.badge_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Lengkap',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Nama lengkap wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Status / Peran',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _roles.map((role) {
                              final selected = _selectedRole == role;
                              return ChoiceChip(
                                label: Text(role),
                                selected: selected,
                                selectedColor: AppColors.primaryContainer,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? AppColors.primaryDark
                                      : AppColors.textPrimary,
                                ),
                                onSelected: (_) =>
                                    setState(() => _selectedRole = role),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _identityController,
                            decoration: const InputDecoration(
                              labelText: 'NIM / NIY / NIPM (Opsional)',
                              hintText: 'Contoh: NIM: 2300018099',
                              prefixIcon: Icon(Icons.numbers_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _unitController,
                            decoration: const InputDecoration(
                              labelText: 'Fakultas / Unit (Opsional)',
                              hintText: 'Contoh: Fakultas Teknologi Industri',
                              prefixIcon: Icon(Icons.school_outlined),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Bagian 2: Parameter Fisik & Medis
                    _FormSectionCard(
                      title: '2. Parameter Fisik & Medis',
                      icon: Icons.monitor_heart_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Golongan Darah *',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _bloodTypes.map((type) {
                              final selected = _selectedBloodType == type;
                              return ChoiceChip(
                                label: Text(type),
                                selected: selected,
                                selectedColor: AppColors.dangerContainer,
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.danger
                                      : AppColors.border,
                                ),
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? AppColors.danger
                                      : AppColors.textPrimary,
                                ),
                                onSelected: (_) =>
                                    setState(() => _selectedBloodType = type),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _heightController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    labelText: 'Tinggi (cm) *',
                                    hintText: '170',
                                    prefixIcon: Icon(Icons.height_rounded),
                                  ),
                                  validator: (v) {
                                    final n = int.tryParse(v?.trim() ?? '');
                                    if (n == null || n < 50 || n > 250) {
                                      return '50–250 cm';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _weightController,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    labelText: 'Berat (kg) *',
                                    hintText: '60',
                                    prefixIcon: Icon(
                                      Icons.monitor_weight_outlined,
                                    ),
                                  ),
                                  validator: (v) {
                                    final n = int.tryParse(v?.trim() ?? '');
                                    if (n == null || n < 15 || n > 300) {
                                      return '15–300 kg';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (bmi != null) ...[
                            const SizedBox(height: 14),
                            Builder(
                              builder: (_) {
                                final (badge, category, color) = _bmiMeta(bmi);
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: color.withAlpha(22),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: color.withAlpha(70),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.accessibility_new_rounded,
                                        color: color,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Estimasi IMT Anda: ${bmi.toStringAsFixed(1)} ($badge)',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: color,
                                              ),
                                            ),
                                            Text(
                                              category,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Bagian 3: Riwayat Kesehatan & Kontak Darurat
                    _FormSectionCard(
                      title: '3. Alergi & Kontak Darurat (Opsional)',
                      icon: Icons.medical_information_outlined,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _allergyController,
                            decoration: const InputDecoration(
                              labelText: 'Alergi Obat / Makanan',
                              hintText: 'Contoh: Tidak ada / Penisilin / Udang',
                              prefixIcon: Icon(Icons.warning_amber_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _chronicController,
                            decoration: const InputDecoration(
                              labelText: 'Riwayat Penyakit Kronis',
                              hintText: 'Contoh: Asma ringan / Maag',
                              prefixIcon: Icon(Icons.history_edu_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emergencyNameController,
                            decoration: const InputDecoration(
                              labelText: 'Nama Kontak Darurat',
                              hintText: 'Contoh: Ibu / Ayah / Wali',
                              prefixIcon: Icon(Icons.contact_phone_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emergencyPhoneController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Nomor Telepon Darurat',
                              hintText: 'Contoh: 0812-3456-7890',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Tombol Simpan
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
                        onPressed: _isSaving ? null : _saveProfile,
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
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isOnboarding
                                    ? 'Simpan & Lanjut ke Beranda'
                                    : 'Simpan Perubahan Profil',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),

                    if (widget.isOnboarding) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: _isSaving ? null : _skipForNow,
                          child: const Text(
                            'Lewati dulu (Isi nanti di Profil)',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
