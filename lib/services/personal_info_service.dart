import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/personal_info.dart';
import 'database_helper.dart';

class PersonalInfoService {
  static const String _storageKey = 'personal_info';
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  // Get stored personal information
  Future<PersonalInfo?> getPersonalInfo() async {
    try {
      final map = await _databaseHelper.getPersonalInfo();
      if (map != null) {
        return _mapToPersonalInfo(map);
      }
      return null;
    } catch (e) {
      print('Error getting personal info: $e');
      return null;
    }
  }

  // Save personal information
  Future<bool> savePersonalInfo(PersonalInfo personalInfo) async {
    try {
      final map = _personalInfoToMap(personalInfo);
      final result = await _databaseHelper.insertPersonalInfo(map);
      return result > 0;
    } catch (e) {
      print('Error saving personal info: $e');
      return false;
    }
  }

  // Check if personal info exists
  Future<bool> hasPersonalInfo() async {
    final info = await getPersonalInfo();
    return info != null;
  }

  // Delete personal information
  Future<bool> deletePersonalInfo() async {
    try {
      final result = await _databaseHelper.deletePersonalInfo();
      return result > 0;
    } catch (e) {
      print('Error deleting personal info: $e');
      return false;
    }
  }

  // Check if name exists (for determining if it's a new person)
  Future<bool> isNameExists(String name) async {
    try {
      final existingInfo = await getPersonalInfo();
      if (existingInfo != null) {
        return existingInfo.name.toLowerCase().trim() == name.toLowerCase().trim();
      }
      return false;
    } catch (e) {
      print('Error checking if name exists: $e');
      return false;
    }
  }

  // Update existing personal information
  Future<bool> updatePersonalInfo(PersonalInfo updatedInfo) async {
    try {
      final existingInfo = await getPersonalInfo();
      if (existingInfo != null) {
        // If name is different, treat as new person
        if (existingInfo.name.toLowerCase().trim() != updatedInfo.name.toLowerCase().trim()) {
          // Delete old data and save new
          await deletePersonalInfo();
          return await savePersonalInfo(updatedInfo);
        } else {
          // Update existing data
          final updated = updatedInfo.copyWith(
            updatedAt: DateTime.now(),
          );
          final map = _personalInfoToMap(updated);
          // Add the ID for update operation
          map[DatabaseHelper.columnId] = existingInfo.hashCode; // Use a consistent ID
          final result = await _databaseHelper.updatePersonalInfo(map);
          return result > 0;
        }
      } else {
        // No existing data, save new
        return await savePersonalInfo(updatedInfo);
      }
    } catch (e) {
      print('Error updating personal info: $e');
      return false;
    }
  }

  // Helper method to convert Map to PersonalInfo
  PersonalInfo _mapToPersonalInfo(Map<String, dynamic> map) {
    return PersonalInfo(
      name: map[DatabaseHelper.columnName] as String,
      dateOfBirth: DateTime.parse(map[DatabaseHelper.columnDateOfBirth] as String),
      age: map[DatabaseHelper.columnAge] as int,
      weight: (map[DatabaseHelper.columnWeight] as num).toDouble(),
      gender: map[DatabaseHelper.columnGender] as String,
      address: map[DatabaseHelper.columnAddress] as String,
      nik: map[DatabaseHelper.columnNik] as String?,
      insuranceNumber: map[DatabaseHelper.columnInsuranceNumber] as String?,
      createdAt: DateTime.parse(map[DatabaseHelper.columnCreatedAt] as String),
      updatedAt: DateTime.parse(map[DatabaseHelper.columnUpdatedAt] as String),
    );
  }

  // Helper method to convert PersonalInfo to Map
  Map<String, dynamic> _personalInfoToMap(PersonalInfo personalInfo) {
    return {
      DatabaseHelper.columnName: personalInfo.name,
      DatabaseHelper.columnDateOfBirth: personalInfo.dateOfBirth.toIso8601String(),
      DatabaseHelper.columnAge: personalInfo.age,
      DatabaseHelper.columnWeight: personalInfo.weight,
      DatabaseHelper.columnGender: personalInfo.gender,
      DatabaseHelper.columnAddress: personalInfo.address,
      DatabaseHelper.columnNik: personalInfo.nik,
      DatabaseHelper.columnInsuranceNumber: personalInfo.insuranceNumber,
      DatabaseHelper.columnCreatedAt: personalInfo.createdAt.toIso8601String(),
      DatabaseHelper.columnUpdatedAt: personalInfo.updatedAt.toIso8601String(),
    };
  }

  // Migration method from SharedPreferences to SQLite
  Future<void> migrateFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      
      if (jsonString != null) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        final personalInfo = PersonalInfo.fromJson(json);
        
        // Save to SQLite
        await savePersonalInfo(personalInfo);
        
        // Clear SharedPreferences data after successful migration
        await prefs.remove(_storageKey);
        print('Successfully migrated personal info to SQLite');
      }
    } catch (e) {
      print('Error during personal info migration: $e');
    }
  }
}
