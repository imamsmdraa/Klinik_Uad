import 'package:flutter/material.dart';
import '../features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../features/appointment/presentation/pages/booking_page.dart';
import '../features/appointment/presentation/pages/queue_page.dart';
import '../features/consultation/presentation/pages/consultation_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/medical_record/presentation/pages/medical_record_page.dart';
import '../features/profile/presentation/pages/complete_profile_page.dart';
import '../features/profile/presentation/pages/digital_medical_card_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/reminder/presentation/pages/medication_reminder_page.dart';
import '../features/auth/presentation/pages/intro_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';

abstract final class AppRouter {
  static const intro = '/intro';
  static const login = '/login';
  static const register = '/register';
  static const home = '/';
  static const booking = '/booking';
  static const queue = '/queue';
  static const medicalRecord = '/medical-record';
  static const reminder = '/reminder';
  static const consultation = '/consultation';
  static const aiAssistant = '/ai-assistant';
  static const profile = '/profile';
  static const completeProfile = '/complete-profile';
  static const digitalCard = '/digital-card';

  static final routes = <String, WidgetBuilder>{
    intro: (_) => const IntroPage(),
    login: (_) => const LoginPage(),
    register: (_) => const RegisterPage(),
    home: (_) => const HomePage(),
    booking: (_) => const BookingPage(),
    queue: (_) => const QueuePage(),
    medicalRecord: (_) => const MedicalRecordPage(),
    reminder: (_) => const MedicationReminderPage(),
    consultation: (_) => const ConsultationPage(),
    aiAssistant: (_) => const AiAssistantPage(),
    profile: (_) => const ProfilePage(),
    completeProfile: (_) => const CompleteProfilePage(isOnboarding: true),
    digitalCard: (_) => const DigitalMedicalCardPage(),
  };
}
