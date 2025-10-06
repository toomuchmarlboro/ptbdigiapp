import 'package:flutter/material.dart';
import 'main_page.dart';
import 'pages/splash_screen.dart';
import 'pages/personal_info_page.dart';
import 'pages/measurement_data_page.dart';
import 'pages/growth_chart_page.dart';
import 'pages/about_page.dart';
import 'services/personal_info_service.dart';
import 'services/migration_service.dart';
import 'services/database_helper.dart';
import 'models/personal_info.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database and perform migration
  await _initializeApp();
  
  runApp(const MyApp());
}

Future<void> _initializeApp() async {
  try {
    print('Initializing DigiPometry app...');
    
    // Initialize database
    final databaseHelper = DatabaseHelper();
    await databaseHelper.database; // This will create the database if it doesn't exist
    
    // Perform migration from SharedPreferences to SQLite
    await MigrationService.performMigration();
    
    print('App initialization completed successfully');
  } catch (e) {
    print('Error during app initialization: $e');
  }
}

class PersonalInfoPageWrapper extends StatefulWidget {
  const PersonalInfoPageWrapper({super.key});

  @override
  State<PersonalInfoPageWrapper> createState() => _PersonalInfoPageWrapperState();
}

class _PersonalInfoPageWrapperState extends State<PersonalInfoPageWrapper> {
  final PersonalInfoService _personalInfoService = PersonalInfoService();
  PersonalInfo? _existingInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    try {
      final info = await _personalInfoService.getPersonalInfo();
      setState(() {
        _existingInfo = info;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // If no existing data, still pass null but the page will handle it
    return PersonalInfoPage(existingInfo: _existingInfo);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Height Monitor',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Open Sans',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/main': (context) => const MainPage(),
        '/personal-info': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final isEdit = args?['edit'] == true;
          
          if (isEdit) {
            return const PersonalInfoPageWrapper();
          } else {
            return const PersonalInfoPage(existingInfo: null);
          }
        },
        '/measurement-data': (context) => const MeasurementDataPage(),
        '/growth-chart': (context) => const GrowthChartPage(),
        '/about': (context) => const AboutPage(),
      },
    );
  }
}
