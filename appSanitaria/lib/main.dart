import 'package:flutter/material.dart';
import 'screens/user_type_selection_screen.dart';
import 'screens/family_registration_screen.dart';
import 'screens/professional_registration_screen.dart';
import 'screens/family_home_screen.dart';
import 'screens/professional_home_screen.dart';
import 'screens/professional_profile_screen.dart';
import 'screens/caregiver_search_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/family_dashboard_screen.dart';
import 'screens/professional_dashboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/family_account_screen.dart';
import 'screens/professional_account_screen.dart';

void main() {
  runApp(const AppSanitaria());
}

class AppSanitaria extends StatelessWidget {
  const AppSanitaria({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Sanitaria',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const UserTypeSelectionScreen(),
      routes: {
        '/register/family': (context) => const FamilyRegistrationScreen(),
        '/register/professional': (context) => const ProfessionalRegistrationScreen(),
        '/home/family': (context) => const FamilyHomeScreen(),
        '/home/professional': (context) => const ProfessionalHomeScreen(),
        '/search/caregivers': (context) => const CaregiverSearchScreen(),
        '/booking': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return BookingScreen(
            professionalName: args?['name'] ?? 'Professional',
            pricePerHour: (args?['pricePerHour'] as num?)?.toDouble() ?? 45,
            pricePerDay: (args?['pricePerDay'] as num?)?.toDouble() ?? 300,
            pricePerWeek: (args?['pricePerWeek'] as num?)?.toDouble() ?? 1500,
          );
        },
        // Profile route expects arguments via Navigator
        '/professional/profile': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return ProfessionalProfileScreen(
            name: args?['name'] ?? 'Professional',
            title: args?['title'] ?? 'Caregiver',
            photoUrl: args?['photoUrl'],
            rating: (args?['rating'] as num?)?.toDouble() ?? 0.0,
            location: args?['location'],
            availabilityText: args?['availabilityText'],
            price: (args?['price'] as num?)?.toDouble() ?? 0.0,
            rateUnit: args?['rateUnit'] ?? 'per service',
          );
        },
        '/chat': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          return ChatScreen(
            conversationId: args?['conversationId'] ?? 'demo-1',
            youLabel: args?['youLabel'] ?? 'You',
            otherLabel: args?['otherLabel'] ?? 'Caregiver',
          );
        },
        '/dashboard/family': (context) => const FamilyDashboardScreen(),
        '/dashboard/professional': (context) => const ProfessionalDashboardScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/account/family': (context) => const FamilyAccountScreen(),
        '/account/professional': (context) => const ProfessionalAccountScreen(),
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'screens/user_type_selection_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healthcare App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const UserTypeSelectionScreen(),
    );
  }
}

