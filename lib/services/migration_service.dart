import 'package:shared_preferences/shared_preferences.dart';
import 'personal_info_service.dart';
import 'measurement_data_service.dart';

class MigrationService {
  static const String _migrationKey = 'migration_to_sqlite_completed';
  
  // Check if migration has already been completed
  static Future<bool> isMigrationCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_migrationKey) ?? false;
    } catch (e) {
      print('Error checking migration status: $e');
      return false;
    }
  }
  
  // Mark migration as completed
  static Future<void> markMigrationCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_migrationKey, true);
      print('Migration marked as completed');
    } catch (e) {
      print('Error marking migration as completed: $e');
    }
  }
  
  // Perform migration from SharedPreferences to SQLite
  static Future<void> performMigration() async {
    try {
      print('Starting migration from SharedPreferences to SQLite...');
      
      final isCompleted = await isMigrationCompleted();
      if (isCompleted) {
        print('Migration already completed, skipping...');
        return;
      }
      
      // Initialize services
      final personalInfoService = PersonalInfoService();
      final measurementDataService = MeasurementDataService();
      
      // Migrate personal info
      await personalInfoService.migrateFromSharedPreferences();
      
      // Migrate measurement data
      await measurementDataService.migrateFromSharedPreferences();
      
      // Mark migration as completed
      await markMigrationCompleted();
      
      print('Migration completed successfully!');
    } catch (e) {
      print('Migration failed: $e');
      // Don't mark as completed if migration failed
    }
  }
  
  // Reset migration status (for testing purposes)
  static Future<void> resetMigrationStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_migrationKey);
      print('Migration status reset');
    } catch (e) {
      print('Error resetting migration status: $e');
    }
  }
}
