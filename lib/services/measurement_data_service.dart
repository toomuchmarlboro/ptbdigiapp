import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/measurement_data.dart';

class MeasurementDataService {
  static const String _storageKey = 'measurement_data';
  
  // Get all measurement data
  Future<List<MeasurementData>> getAllMeasurementData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      
      if (jsonString != null) {
        final jsonList = jsonDecode(jsonString) as List<dynamic>;
        return jsonList.map((json) => MeasurementData.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting measurement data: $e');
      return [];
    }
  }

  // Get measurement data for a specific person
  Future<List<MeasurementData>> getMeasurementDataForPerson(String personName) async {
    try {
      final allData = await getAllMeasurementData();
      return allData.where((data) => 
        data.personName.toLowerCase().trim() == personName.toLowerCase().trim()
      ).toList();
    } catch (e) {
      print('Error getting measurement data for person: $e');
      return [];
    }
  }

  // Save measurement data
  Future<bool> saveMeasurementData(MeasurementData measurementData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingData = await getAllMeasurementData();
      
      // Add new measurement data
      existingData.add(measurementData);
      
      // Sort by date (newest first)
      existingData.sort((a, b) => b.measurementDate.compareTo(a.measurementDate));
      
      final jsonString = jsonEncode(existingData.map((data) => data.toJson()).toList());
      return await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      print('Error saving measurement data: $e');
      return false;
    }
  }

  // Delete measurement data
  Future<bool> deleteMeasurementData(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingData = await getAllMeasurementData();
      
      existingData.removeWhere((data) => data.id == id);
      
      final jsonString = jsonEncode(existingData.map((data) => data.toJson()).toList());
      return await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      print('Error deleting measurement data: $e');
      return false;
    }
  }

  // Delete all measurement data for a person
  Future<bool> deleteAllMeasurementDataForPerson(String personName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingData = await getAllMeasurementData();
      
      existingData.removeWhere((data) => 
        data.personName.toLowerCase().trim() == personName.toLowerCase().trim()
      );
      
      final jsonString = jsonEncode(existingData.map((data) => data.toJson()).toList());
      return await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      print('Error deleting measurement data for person: $e');
      return false;
    }
  }

  // Check if measurement data exists
  Future<bool> hasMeasurementData() async {
    final data = await getAllMeasurementData();
    return data.isNotEmpty;
  }

  // Get unique person names
  Future<List<String>> getUniquePersonNames() async {
    try {
      final allData = await getAllMeasurementData();
      final names = allData.map((data) => data.personName).toSet().toList();
      names.sort(); // Sort alphabetically
      return names;
    } catch (e) {
      print('Error getting unique person names: $e');
      return [];
    }
  }

  // Get latest measurement for a person
  Future<MeasurementData?> getLatestMeasurementForPerson(String personName) async {
    try {
      final personData = await getMeasurementDataForPerson(personName);
      if (personData.isNotEmpty) {
        // Sort by date and return the latest
        personData.sort((a, b) => b.measurementDate.compareTo(a.measurementDate));
        return personData.first;
      }
      return null;
    } catch (e) {
      print('Error getting latest measurement for person: $e');
      return null;
    }
  }
}
