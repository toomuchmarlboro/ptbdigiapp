import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/personal_info.dart';

class PersonalInfoService {
  static const String _storageKey = 'personal_info';
  
  // Get stored personal information
  Future<PersonalInfo?> getPersonalInfo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      
      if (jsonString != null) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        return PersonalInfo.fromJson(json);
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
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(personalInfo.toJson());
      return await prefs.setString(_storageKey, jsonString);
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
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_storageKey);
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
          return await savePersonalInfo(updated);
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
}
