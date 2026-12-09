import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/demo_account.dart';
import '../../../../providers/app_providers.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_shadows.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_cards.dart';
import '../../../../shared/widgets/app_dialogs.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../appointment/presentation/pages/booking_page.dart';
import '../../../appointment/presentation/pages/queue_page.dart';
import '../../../consultation/presentation/pages/consultation_page.dart';
import '../../../medical_record/presentation/pages/medical_record_page.dart';
import '../../../profile/presentation/pages/digital_medical_card_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../reminder/presentation/pages/medication_reminder_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<NavigationItemData> _navItems = [
    NavigationItemData(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Beranda',
    ),
    NavigationItemData(
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month_rounded,
      label: 'Janji Temu',
    ),
    NavigationItemData(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
      label: 'Rekam Medis',
    ),
    NavigationItemData(
      icon: Icons.notifications_none_outlined,
      selectedIcon: Icons.notifications_rounded,
      label: 'Pengingat',
    ),
    NavigationItemData(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveNavigationScaffold(
      currentIndex: _selectedIndex,
      onNavigationIndexChanged: (index) {
        setState(() => _selectedIndex = index);
      },
      items: _navItems,
      children: [
        _HomeOverview(
          onBookAppointment: () => setState(() => _selectedIndex = 1),
          onNavigateToTab: (index) => setState(() => _selectedIndex = index),
        ),
        const BookingPage(),
        MedicalRecordPage(active: _selectedIndex == 2),
        const MedicationReminderPage(),
        const ProfilePage(),
      ],
    );
  }
}

class _HomeOverview extends ConsumerWidget {
  const _HomeOverview({
    required this.onBookAppointment,
    required this.onNavigateToTab,
  });

  final VoidCallback onBookAppointment;
  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _HomeHeader(
              user: user,
              onNotificationTap: () => onNavigateToTab(3),
              onProfileTap: () => onNavigateToTab(4),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _HeroHealthBanner(
                  user: user,
                  onBookTap: onBookAppointment,
                  onCardTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DigitalMedicalCardPage(),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _ActiveQueueCard(
                  user: user,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const QueuePage()),
                  ),
                ),
                const SizedBox(height: 22),
                _SectionTitleRow(
                  title: 'Tips & Artikel',
                  action: 'Jelajahi',
                  onTap: () => AppSnackBar.showInfo(
                    context,
                    'Menampilkan artikel kesehatan terbaru Klinik UAD',
                  ),
                ),
                const SizedBox(height: 12),
                const _ArticleRow(),
                const SizedBox(height: 24),
                _QuickAccessSection(
                  onBookAppointment: onBookAppointment,
                  onMedicalRecord: () => onNavigateToTab(2),
                  onMedication: () => onNavigateToTab(3),
                  onConsultation: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ConsultationPage()),
                  ),
                  onDigitalCard: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DigitalMedicalCardPage(),
                    ),
                  ),
                  onHealthProfile: () => onNavigateToTab(4),
                ),
                const SizedBox(height: 24),
                _SectionTitleRow(
                  title: 'Ringkasan Hari Ini',
                  action: 'Lihat semua',
                  onTap: () => onNavigateToTab(2),
                ),
                const SizedBox(height: 12),
                _SummaryRow(user: user),
                const SizedBox(height: 16),
                _HealthChartGrid(user: user),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.user,
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  final DemoAccount user;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppShadows.subtle,
                ),
                child: Image.asset(
                  'assets/icon/logo_klinik_uad.png',
                  width: 36,
                  height: 36,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KLINIK UAD',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      'Layanan kesehatan kampus',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Notification Button with subtle live dot
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppShadows.subtle,
                    ),
                    child: IconButton(
                      onPressed: onNotificationTap,
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 23,
                        color: AppColors.primaryDark,
                      ),
                      tooltip: 'Notifikasi',
                    ),
                  ),
                  Positioned(
                    right: 11,
                    top: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: AppShadows.subtle,
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroHealthBanner extends StatelessWidget {
  const _HeroHealthBanner({
    required this.user,
    required this.onBookTap,
    required this.onCardTap,
  });

  final DemoAccount user;
  final VoidCallback onBookTap;
  final VoidCallback onCardTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppShadows.primaryGlow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: 204,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/background/background.png',
                fit: BoxFit.cover,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF072E21).withAlpha(235),
                      AppColors.primary.withAlpha(205),
                      AppColors.accent.withAlpha(165),
                    ],
                  ),
                ),
              ),
              // Subtle decorative glow circles
              Positioned(
                right: -28,
                top: -28,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(20),
                  ),
                ),
              ),
              Positioned(
                right: 26,
                bottom: -36,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(32),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withAlpha(65),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_user_rounded,
                                color: Color(0xFF86EFAC),
                                size: 13,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                user.roleLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: onCardTap,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(32),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.qr_code_2_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Kartu Pasien',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Halo, ${user.firstName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Berikut ringkasan kesehatan harian Anda.',
                      style: TextStyle(
                        color: Colors.white.withAlpha(220),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        _HeroTag(
                          label: 'Buat Janji',
                          icon: Icons.calendar_today_rounded,
                          filled: true,
                          onTap: onBookTap,
                        ),
                        const SizedBox(width: 10),
                        const _HeroTag(
                          label: 'Kondisi Sehat',
                          icon: Icons.favorite_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({
    required this.label,
    required this.icon,
    this.filled = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? Colors.white : Colors.white.withAlpha(28),
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            border: filled
                ? null
                : Border.all(color: Colors.white.withAlpha(90)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13.5,
                color: filled ? AppColors.primaryDark : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: filled ? AppColors.primaryDark : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveQueueCard extends StatelessWidget {
  const _ActiveQueueCard({required this.user, required this.onTap});

  final DemoAccount user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      borderColor: AppColors.primary.withAlpha(60),
      borderWidth: 1.3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const StatusBadge(
                          label: 'Antrean Aktif',
                          type: BadgeType.success,
                          icon: Icons.circle,
                          isSmall: true,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          user.queueTime,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.queuePoli,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.queueDoctor,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Nomor',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      user.queueNumber,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: 0.68,
              minHeight: 7,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sedang dilayani: ${user.queueNowServing}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    user.queueWaitMinutes,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAccessSection extends StatelessWidget {
  const _QuickAccessSection({
    required this.onBookAppointment,
    required this.onMedicalRecord,
    required this.onMedication,
    required this.onConsultation,
    required this.onDigitalCard,
    required this.onHealthProfile,
  });

  final VoidCallback onBookAppointment;
  final VoidCallback onMedicalRecord;
  final VoidCallback onMedication;
  final VoidCallback onConsultation;
  final VoidCallback onDigitalCard;
  final VoidCallback onHealthProfile;

  @override
  Widget build(BuildContext context) {
    final services = [
      (
        Icons.event_available_rounded,
        'Daftar Dokter',
        AppColors.primary,
        AppColors.primaryContainer,
        onBookAppointment,
      ),
      (
        Icons.folder_shared_rounded,
        'Rekam Medis',
        AppColors.accent,
        AppColors.accentContainer,
        onMedicalRecord,
      ),
      (
        Icons.medication_rounded,
        'Jadwal Obat',
        const Color(0xFFD97706),
        AppColors.warningContainer,
        onMedication,
      ),
      (
        Icons.psychology_rounded,
        'Konseling',
        const Color(0xFF7C3AED),
        const Color(0xFFF3E8FF),
        onConsultation,
      ),
      (
        Icons.badge_rounded,
        'Kartu Digital',
        AppColors.info,
        AppColors.infoContainer,
        onDigitalCard,
      ),
      (
        Icons.monitor_heart_rounded,
        'Profil Medis',
        AppColors.danger,
        AppColors.dangerContainer,
        onHealthProfile,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Layanan Utama',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.96,
          ),
          itemBuilder: (context, index) {
            final item = services[index];
            return _QuickAccessTile(
              icon: item.$1,
              label: item.$2,
              iconColor: item.$3,
              iconBg: item.$4,
              onPressed: item.$5,
            );
          },
        ),
      ],
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  const _QuickAccessTile({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.iconBg,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            action,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ArticleCard(
            title: 'Awali Hari Sehat',
            subtitle: '3 mnt baca • Nutrisi',
            category: 'Nutrisi',
            icon: Icons.eco_rounded,
            gradient: const [Color(0xFF1F7A4D), Color(0xFF4CC38A)],
            summary:
                'Sarapan seimbang dengan protein dan serat membantu menjaga fokus kuliah serta kestabilan gula darah sepanjang pagi.',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ArticleCard(
            title: 'Napas 5 Menit',
            subtitle: '2 mnt baca • Relaksasi',
            category: 'Relaksasi',
            icon: Icons.self_improvement_rounded,
            gradient: const [Color(0xFF0F766E), Color(0xFF2DD4BF)],
            summary:
                'Latihan pernapasan 4-7-8 selama 5 menit efektif menurunkan ketegangan dan membantu kualitas tidur lebih baik.',
          ),
        ),
      ],
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.gradient,
    required this.summary,
  });

  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final List<Color> gradient;
  final String summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            AppBottomSheet.show(
              context: context,
              title: title,
              subtitle: subtitle,
              content: Text(
                summary,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: AppColors.textPrimary,
                ),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 92,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: gradient,
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(45),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Icon(
                        icon,
                        color: Colors.white.withAlpha(220),
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.user});

  final DemoAccount user;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryItem(
            value: '${user.heartRateBpm}',
            unit: 'bpm',
            label: 'Detak Jantung',
            color: AppColors.primary,
            tint: AppColors.primaryContainer,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryItem(
            value: user.sleepScore,
            unit: 'skor',
            label: 'Skor Tidur',
            color: AppColors.info,
            tint: AppColors.infoContainer,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryItem(
            value: user.stressLevel,
            unit: 'tingkat',
            label: 'Stres',
            color: const Color(0xFFD97706),
            tint: AppColors.warningContainer,
          ),
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.value,
    required this.unit,
    required this.label,
    required this.color,
    required this.tint,
  });

  final String value;
  final String unit;
  final String label;
  final Color color;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            unit,
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthChartGrid extends StatelessWidget {
  const _HealthChartGrid({required this.user});

  final DemoAccount user;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.24,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _HealthChart(
          title: 'Detak Jantung',
          value: '${user.heartRateBpm} bpm',
          icon: Icons.monitor_heart_outlined,
          accentColor: AppColors.primary,
          bars: const [0.58, 0.44, 0.78, 0.90, 0.64, 0.50, 0.76],
        ),
        _HealthChart(
          title: 'Durasi Tidur',
          value: user.sleepDuration,
          icon: Icons.nightlight_outlined,
          accentColor: AppColors.info,
          bars: const [0.70, 0.85, 0.62, 0.92, 0.80, 0.88, 0.95],
        ),
        _HealthChart(
          title: 'Tekanan Darah',
          value: user.bloodPressure,
          icon: Icons.favorite_border_rounded,
          accentColor: AppColors.accent,
          bars: const [0.68, 0.74, 0.70, 0.72, 0.76, 0.72, 0.75],
        ),
        _HealthChart(
          title: 'Tingkat Stres',
          value: user.stressLevel,
          icon: Icons.psychology_outlined,
          accentColor: const Color(0xFFD97706),
          bars: const [0.42, 0.35, 0.55, 0.30, 0.28, 0.40, 0.26],
        ),
      ],
    );
  }
}

class _HealthChart extends StatelessWidget {
  const _HealthChart({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.bars,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;
  final List<double> bars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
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
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: accentColor, size: 17),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 40,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < bars.length; i++) ...[
                  Expanded(
                    child: Container(
                      height: 40 * bars[i],
                      decoration: BoxDecoration(
                        color: i == bars.length - 1
                            ? accentColor
                            : accentColor.withAlpha(115),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(5),
                        ),
                      ),
                    ),
                  ),
                  if (i < bars.length - 1) const SizedBox(width: 5),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
