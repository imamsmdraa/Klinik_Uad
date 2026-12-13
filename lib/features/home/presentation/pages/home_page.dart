import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/demo_account.dart';
import '../../../../providers/app_providers.dart';
import '../../../../shared/theme/app_colors.dart';
import '../../../../shared/theme/app_shadows.dart';
import '../../../../shared/widgets/app_dialogs.dart';
import '../../../../shared/widgets/health_visuals.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../ai_assistant/presentation/pages/ai_assistant_page.dart';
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

class _HomeOverview extends ConsumerStatefulWidget {
  const _HomeOverview({
    required this.onBookAppointment,
    required this.onNavigateToTab,
  });

  final VoidCallback onBookAppointment;
  final ValueChanged<int> onNavigateToTab;

  @override
  ConsumerState<_HomeOverview> createState() => _HomeOverviewState();
}

class _HomeOverviewState extends ConsumerState<_HomeOverview> {
  bool _quickDoseTaken = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Curved Deep-Emerald Hero + Overlapping Floating Clinic Queue Ticket
          SliverToBoxAdapter(
            child: _CurvedHeroWithTicket(
              user: user,
              onNotificationTap: () => widget.onNavigateToTab(3),
              onProfileTap: () => widget.onNavigateToTab(4),
              onBookTap: widget.onBookAppointment,
              onCardTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const DigitalMedicalCardPage(),
                ),
              ),
              onQueueTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const QueuePage()),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Asisten AI Kesehatan (Gemini) sebelum Tips & Artikel
                _AiAssistantHomeCard(
                  onOpenChat: ([prompt]) => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AiAssistantPage(initialPrompt: prompt),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Tips & Artikel (Editorial Gradient Cards)
                _SectionTitleRow(
                  title: 'Tips & Artikel',
                  subtitle: 'Edukasi kesehatan pilihan hari ini',
                  action: 'Jelajahi',
                  onTap: () => AppSnackBar.showInfo(
                    context,
                    'Menampilkan artikel kesehatan terbaru Klinik UAD',
                  ),
                ),
                const SizedBox(height: 12),
                const _ArticleCarousel(),
                const SizedBox(height: 24),

                // Layanan Utama (Featured Bento + Compact Shortcut Dock)
                const _SectionTitleRow(
                  title: 'Layanan Utama',
                  subtitle: 'Akses cepat fasilitas Klinik Pratama UAD',
                ),
                const SizedBox(height: 12),
                _BentoServicesSection(
                  onBookAppointment: widget.onBookAppointment,
                  onMedicalRecord: () => widget.onNavigateToTab(2),
                  onMedication: () => widget.onNavigateToTab(3),
                  onConsultation: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ConsultationPage()),
                  ),
                  onDigitalCard: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DigitalMedicalCardPage(),
                    ),
                  ),
                  onHealthProfile: () => widget.onNavigateToTab(4),
                ),
                const SizedBox(height: 20),

                // Interactive Next Medication Card
                _UpcomingMedicationStrip(
                  isTaken: _quickDoseTaken,
                  onToggle: () {
                    setState(() => _quickDoseTaken = !_quickDoseTaken);
                    if (_quickDoseTaken) {
                      AppSnackBar.showSuccess(
                        context,
                        'Paracetamol 500 mg ditandai sudah diminum!',
                      );
                    }
                  },
                  onOpenAll: () => widget.onNavigateToTab(3),
                ),
                const SizedBox(height: 26),

                // Ringkasan Hari Ini (Dark Emerald Spotlight + Smooth Sparkline Grid)
                _SectionTitleRow(
                  title: 'Ringkasan Hari Ini',
                  subtitle: 'Pantauan kondisi vital terkini Anda',
                  action: 'Lihat semua',
                  onTap: () => widget.onNavigateToTab(2),
                ),
                const SizedBox(height: 12),
                _HealthSpotlightBanner(user: user),
                const SizedBox(height: 14),
                _SparklineMetricGrid(user: user),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvedHeroWithTicket extends StatelessWidget {
  const _CurvedHeroWithTicket({
    required this.user,
    required this.onNotificationTap,
    required this.onProfileTap,
    required this.onBookTap,
    required this.onCardTap,
    required this.onQueueTap,
  });

  final DemoAccount user;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;
  final VoidCallback onBookTap;
  final VoidCallback onCardTap;
  final VoidCallback onQueueTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Deep Emerald Curved Top Canvas
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: 72,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(34),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF072D20),
                        Color(0xFF145E3E),
                        Color(0xFF1F7A4D),
                      ],
                    ),
                  ),
                ),
                // Decorative Ambient Orbs
                Positioned(
                  right: -46,
                  top: -32,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF4CC38A).withAlpha(32),
                    ),
                  ),
                ),
                Positioned(
                  left: -38,
                  bottom: 18,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2DD4BF).withAlpha(24),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Foreground Content
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Brand Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/icon/logo_klinik_uad.png',
                        width: 34,
                        height: 34,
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
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          Text(
                            'Layanan kesehatan kampus',
                            style: TextStyle(
                              color: Color(0xFFBDE8D1),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Notification Glass Button
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(28),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withAlpha(45),
                            ),
                          ),
                          child: IconButton(
                            onPressed: onNotificationTap,
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              size: 22,
                              color: Colors.white,
                            ),
                            tooltip: 'Notifikasi',
                          ),
                        ),
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B6B),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF0E4A33),
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    // Avatar Button
                    GestureDetector(
                      onTap: onProfileTap,
                      child: Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF86EFAC),
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 19,
                          backgroundColor: Colors.white,
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Greeting + Quick Action Pills
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(26),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withAlpha(50),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.verified_rounded,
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
                          const SizedBox(height: 8),
                          Text(
                            'Halo, ${user.firstName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Berikut ringkasan kesehatan harian Anda.',
                            style: TextStyle(
                              color: Color(0xFFD5F3E3),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Quick QR Card Pill
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: onCardTap,
                        borderRadius: BorderRadius.circular(14),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.qr_code_2_rounded,
                                color: AppColors.primaryDark,
                                size: 22,
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Kartu QR',
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Floating Clinic Boarding-Pass Queue Ticket
                _ClinicQueueTicket(
                  user: user,
                  onTap: onQueueTap,
                  onBookTap: onBookTap,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ClinicQueueTicket extends StatelessWidget {
  const _ClinicQueueTicket({
    required this.user,
    required this.onTap,
    required this.onBookTap,
  });

  final DemoAccount user;
  final VoidCallback onTap;
  final VoidCallback onBookTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.elevated,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Row(
                  children: [
                    // Queue Badge Box
                    Container(
                      width: 72,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: AppShadows.primaryGlow,
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'ANTREAN',
                            style: TextStyle(
                              color: Color(0xFFBDE8D1),
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            user.queueNumber,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      size: 7,
                                      color: AppColors.success,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Antrean Aktif',
                                      style: TextStyle(
                                        color: AppColors.primaryDark,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Text(
                                user.queueTime,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            user.queuePoli,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            user.queueDoctor,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const DashedDivider(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: const LinearProgressIndicator(
                              value: 0.70,
                              minHeight: 7,
                              backgroundColor: AppColors.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Dilayani: ${user.queueNowServing}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.schedule_rounded,
                                    size: 13,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    user.queueWaitMinutes,
                                    style: const TextStyle(
                                      fontSize: 11.5,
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
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleCarousel extends StatelessWidget {
  const _ArticleCarousel();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _EditorialArticleCard(
            title: 'Awali Hari Sehat',
            subtitle: '3 mnt baca • Nutrisi',
            category: 'Nutrisi',
            icon: Icons.eco_rounded,
            gradient: const [Color(0xFF0E5A3B), Color(0xFF2FA36B)],
            tips: const [
              'Awali pagi dengan 1–2 gelas air putih hangat.',
              'Pilih sarapan tinggi protein dan serat agar fokus kuliah terjaga.',
              'Batasi gula tambahan untuk menjaga energi tetap stabil.',
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _EditorialArticleCard(
            title: 'Napas 5 Menit',
            subtitle: '2 mnt baca • Relaksasi',
            category: 'Relaksasi',
            icon: Icons.self_improvement_rounded,
            gradient: const [Color(0xFF0D5B66), Color(0xFF14B8A6)],
            tips: const [
              'Tarik napas perlahan melalui hidung selama 4 detik.',
              'Tahan napas dengan rileks selama 7 detik.',
              'Hembuskan perlahan lewat mulut selama 8 detik, ulangi 4 kali.',
            ],
          ),
        ),
      ],
    );
  }
}

class _EditorialArticleCard extends StatelessWidget {
  const _EditorialArticleCard({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.gradient,
    required this.tips,
  });

  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final List<Color> gradient;
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withAlpha(60),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            AppBottomSheet.show(
              context: context,
              title: title,
              subtitle: subtitle,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final tip in tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tip,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  bottom: -22,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(24),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Icon(
                    icon,
                    color: Colors.white.withAlpha(190),
                    size: 28,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(42),
                          borderRadius: BorderRadius.circular(20),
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
                      const Spacer(),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withAlpha(215),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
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

class _BentoServicesSection extends StatelessWidget {
  const _BentoServicesSection({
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
    return Column(
      children: [
        // 2 Featured Primary Bento Action Cards
        Row(
          children: [
            Expanded(
              child: _FeaturedActionCard(
                title: 'Daftar Dokter',
                subtitle: 'Poli Umum & Gigi',
                icon: Icons.event_available_rounded,
                gradient: const [Color(0xFF0D5B66), Color(0xFF14B8A6)],
                onTap: onBookAppointment,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _FeaturedActionCard(
                title: 'Konseling',
                subtitle: 'Psikolog Rahasia',
                icon: Icons.psychology_rounded,
                gradient: const [Color(0xFF0D5B66), Color(0xFF14B8A6)],
                onTap: onConsultation,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4 Compact Elevated Shortcut Pills
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              Expanded(
                child: _CompactShortcutItem(
                  icon: Icons.folder_shared_rounded,
                  label: 'Rekam Medis',
                  gradient: const [Color(0xFF0F766E), Color(0xFF14B8A6)],
                  onTap: onMedicalRecord,
                ),
              ),
              Expanded(
                child: _CompactShortcutItem(
                  icon: Icons.medication_rounded,
                  label: 'Jadwal Obat',
                  gradient: const [Color(0xFF0F766E), Color(0xFF14B8A6)],
                  onTap: onMedication,
                ),
              ),
              Expanded(
                child: _CompactShortcutItem(
                  icon: Icons.badge_rounded,
                  label: 'Kartu Digital',
                  gradient: const [Color(0xFF0F766E), Color(0xFF14B8A6)],
                  onTap: onDigitalCard,
                ),
              ),
              Expanded(
                child: _CompactShortcutItem(
                  icon: Icons.monitor_heart_rounded,
                  label: 'Profil Medis',
                  gradient: const [Color(0xFF0F766E), Color(0xFF14B8A6)],
                  onTap: onHealthProfile,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeaturedActionCard extends StatelessWidget {
  const _FeaturedActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withAlpha(65),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(42),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: Colors.white, size: 22),
                    ),
                    Icon(
                      Icons.arrow_outward_rounded,
                      color: Colors.white.withAlpha(200),
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withAlpha(215),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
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

class _CompactShortcutItem extends StatelessWidget {
  const _CompactShortcutItem({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: gradient.first.withAlpha(60),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingMedicationStrip extends StatelessWidget {
  const _UpcomingMedicationStrip({
    required this.isTaken,
    required this.onToggle,
    required this.onOpenAll,
  });

  final bool isTaken;
  final VoidCallback onToggle;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isTaken ? AppColors.successContainer : const Color(0xFFFFFBF2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isTaken
              ? AppColors.success.withAlpha(80)
              : AppColors.warning.withAlpha(90),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onOpenAll,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: isTaken
                        ? AppColors.success
                        : const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isTaken
                        ? Icons.check_rounded
                        : Icons.medication_liquid_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTaken
                            ? 'SUDAH DIMINUM · 12:30 WIB'
                            : 'PENGINGAT OBAT · 12:30 WIB',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: isTaken
                              ? AppColors.primaryDark
                              : const Color(0xFFB45309),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Paracetamol 500 mg',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          decoration: isTaken
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const Text(
                        '1 Tablet · Sesudah makan siang',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onToggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: isTaken
                        ? AppColors.primary
                        : const Color(0xFFD97706),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isTaken ? 'Selesai' : 'Minum',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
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

class _HealthSpotlightBanner extends StatelessWidget {
  const _HealthSpotlightBanner({required this.user});

  final DemoAccount user;

  double _parsePercent(String text) {
    final cleaned = text.replaceAll(RegExp(r'[^0-9.]'), '');
    final value = double.tryParse(cleaned) ?? 90;
    return (value / 100).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final sleepProgress = _parsePercent(user.sleepScore);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A3325), Color(0xFF134E3A), Color(0xFF16694D)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.primaryGlow,
      ),
      child: Row(
        children: [
          RadialGaugeWidget(
            progress: sleepProgress,
            valueText: user.sleepScore,
            subtitle: 'Skor',
            size: 82,
            strokeWidth: 8,
            trackColor: Colors.white.withAlpha(35),
            colors: const [Color(0xFF4ADE80), Color(0xFF2DD4BF)],
            valueColor: Colors.white,
            subtitleColor: const Color(0xFFBDE8D1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF86EFAC),
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Indeks Kebugaran Harian',
                      style: TextStyle(
                        color: Color(0xFFBDE8D1),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Kondisi Tubuh Prima',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _DarkMetricChip(
                      icon: Icons.favorite_rounded,
                      label: '${user.heartRateBpm} bpm',
                    ),
                    _DarkMetricChip(
                      icon: Icons.nightlight_round,
                      label: user.sleepDuration,
                    ),
                    _DarkMetricChip(
                      icon: Icons.spa_rounded,
                      label: 'Stres ${user.stressLevel}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkMetricChip extends StatelessWidget {
  const _DarkMetricChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(24),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withAlpha(35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF86EFAC)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklineMetricGrid extends StatelessWidget {
  const _SparklineMetricGrid({required this.user});

  final DemoAccount user;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.08,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _SparklineCard(
          title: 'Detak Jantung',
          value: '${user.heartRateBpm}',
          unit: 'bpm',
          statusLabel: 'Stabil',
          icon: Icons.monitor_heart_rounded,
          accentColor: AppColors.primary,
          surfaceTint: const Color(0xFFF3FBF6),
          points: const [0.48, 0.62, 0.54, 0.78, 0.66, 0.72, 0.68],
        ),
        _SparklineCard(
          title: 'Durasi Tidur',
          value: user.sleepDuration,
          unit: '',
          statusLabel: 'Optimal',
          icon: Icons.nightlight_round,
          accentColor: AppColors.info,
          surfaceTint: const Color(0xFFF2F9FE),
          points: const [0.58, 0.74, 0.64, 0.86, 0.78, 0.84, 0.92],
        ),
        _SparklineCard(
          title: 'Tekanan Darah',
          value: user.bloodPressure,
          unit: 'mmHg',
          statusLabel: 'Normal',
          icon: Icons.favorite_rounded,
          accentColor: AppColors.accent,
          surfaceTint: const Color(0xFFF1FBF9),
          points: const [0.60, 0.65, 0.62, 0.68, 0.64, 0.66, 0.67],
        ),
        _SparklineCard(
          title: 'Tingkat Stres',
          value: user.stressLevel,
          unit: '',
          statusLabel: 'Terkendali',
          icon: Icons.psychology_rounded,
          accentColor: const Color(0xFFD97706),
          surfaceTint: const Color(0xFFFFFAF0),
          points: const [0.68, 0.56, 0.60, 0.44, 0.38, 0.42, 0.30],
        ),
      ],
    );
  }
}

class _SparklineCard extends StatelessWidget {
  const _SparklineCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.statusLabel,
    required this.icon,
    required this.accentColor,
    required this.surfaceTint,
    required this.points,
  });

  final String title;
  final String value;
  final String unit;
  final String statusLabel;
  final IconData icon;
  final Color accentColor;
  final Color surfaceTint;
  final List<double> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, surfaceTint],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentColor.withAlpha(42)),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(26),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accentColor, size: 17),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                if (unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Spacer(),
          SmoothSparkline(points: points, color: accentColor, height: 42),
        ],
      ),
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({
    required this.title,
    this.subtitle,
    this.action,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
        if (action != null && onTap != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: AppColors.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              action!,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

class _AiAssistantHomeCard extends StatelessWidget {
  const _AiAssistantHomeCard({required this.onOpenChat});

  final void Function([String? prompt]) onOpenChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A3325), Color(0xFF0D5B66), Color(0xFF147A5E)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D5B66).withAlpha(65),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => onOpenChat(),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(32),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFF86EFAC),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Tanya Asisten AI',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6),
                              _AiGeminiPill(),
                            ],
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Tanya jawab gejala ringan, obat, & layanan Klinik UAD',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFFD5F3E3),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Tanya sesuatu seputar kesehatan Anda...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _AiQuickChip(
                      label: 'Cek gejala demam',
                      onTap: () => onOpenChat(
                        'Apa pertolongan pertama saat demam ringan?',
                      ),
                    ),
                    _AiQuickChip(
                      label: 'Aturan minum obat',
                      onTap: () => onOpenChat(
                        'Bagaimana aturan minum obat sesudah makan yang benar?',
                      ),
                    ),
                    _AiQuickChip(
                      label: 'Info poli UAD',
                      onTap: () => onOpenChat(
                        'Poli apa saja yang tersedia di Klinik UAD?',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AiGeminiPill extends StatelessWidget {
  const _AiGeminiPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(34),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withAlpha(55)),
      ),
      child: const Text(
        'Gemini',
        style: TextStyle(
          color: Color(0xFF86EFAC),
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _AiQuickChip extends StatelessWidget {
  const _AiQuickChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withAlpha(26),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withAlpha(45)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
