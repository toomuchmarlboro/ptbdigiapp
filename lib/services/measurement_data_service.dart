import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/measurement_data.dart';
import 'database_helper.dart';

class MeasurementDataService {
  static const String _storageKey = 'measurement_data';
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  // Get all measurement data
  Future<List<MeasurementData>> getAllMeasurementData() async {
    try {
      final maps = await _databaseHelper.getAllMeasurementData();
      return maps.map((map) => _mapToMeasurementData(map)).toList();
    } catch (e) {
      print('Error getting measurement data: $e');
      return [];
    }
  }

  // Get measurement data for a specific person
  Future<List<MeasurementData>> getMeasurementDataForPerson(String personName) async {
    try {
      final maps = await _databaseHelper.getMeasurementDataForPerson(personName);
      return maps.map((map) => _mapToMeasurementData(map)).toList();
    } catch (e) {
      print('Error getting measurement data for person: $e');
      return [];
    }
  }

  // Save measurement data
  Future<bool> saveMeasurementData(MeasurementData measurementData) async {
    try {
      final map = _measurementDataToMap(measurementData);
      final result = await _databaseHelper.insertMeasurementData(map);
      return result > 0;
    } catch (e) {
      print('Error saving measurement data: $e');
      return false;
    }
  }

  // Delete measurement data
  Future<bool> deleteMeasurementData(String id) async {
    try {
      final result = await _databaseHelper.deleteMeasurementData(id);
      return result > 0;
    } catch (e) {
      print('Error deleting measurement data: $e');
      return false;
    }
  }

  // Delete all measurement data for a person
  Future<bool> deleteAllMeasurementDataForPerson(String personName) async {
    try {
      final result = await _databaseHelper.deleteAllMeasurementDataForPerson(personName);
      return result > 0;
    } catch (e) {
      print('Error deleting measurement data for person: $e');
      return false;
    }
  }

  // Check if measurement data exists
  Future<bool> hasMeasurementData() async {
    return await _databaseHelper.hasMeasurementData();
  }

  // Get unique person names
  Future<List<String>> getUniquePersonNames() async {
    try {
      return await _databaseHelper.getUniquePersonNames();
    } catch (e) {
      print('Error getting unique person names: $e');
      return [];
    }
  }

  // Get latest measurement for a person
  Future<MeasurementData?> getLatestMeasurementForPerson(String personName) async {
    try {
      final map = await _databaseHelper.getLatestMeasurementForPerson(personName);
      if (map != null) {
        return _mapToMeasurementData(map);
      }
      return null;
    } catch (e) {
      print('Error getting latest measurement for person: $e');
      return null;
    }
  }

  // Helper method to convert Map to MeasurementData
  MeasurementData _mapToMeasurementData(Map<String, dynamic> map) {
    return MeasurementData(
      id: map[DatabaseHelper.columnMeasurementId] as String,
      personName: map[DatabaseHelper.columnPersonName] as String,
      height: (map[DatabaseHelper.columnHeight] as num).toDouble(),
      weight: (map[DatabaseHelper.columnMeasurementWeight] as num).toDouble(),
      age: map[DatabaseHelper.columnMeasurementAge] as int,
      gender: map[DatabaseHelper.columnMeasurementGender] as String,
      measurementDate: DateTime.parse(map[DatabaseHelper.columnMeasurementDate] as String),
      bmi: (map[DatabaseHelper.columnBmi] as num).toDouble(),
      createdAt: DateTime.parse(map[DatabaseHelper.columnMeasurementCreatedAt] as String),
    );
  }

  // Helper method to convert MeasurementData to Map
  Map<String, dynamic> _measurementDataToMap(MeasurementData measurementData) {
    return {
      DatabaseHelper.columnMeasurementId: measurementData.id,
      DatabaseHelper.columnPersonName: measurementData.personName,
      DatabaseHelper.columnHeight: measurementData.height,
      DatabaseHelper.columnMeasurementWeight: measurementData.weight,
      DatabaseHelper.columnMeasurementAge: measurementData.age,
      DatabaseHelper.columnMeasurementGender: measurementData.gender,
      DatabaseHelper.columnMeasurementDate: measurementData.measurementDate.toIso8601String(),
      DatabaseHelper.columnBmi: measurementData.bmi,
      DatabaseHelper.columnMeasurementCreatedAt: measurementData.createdAt.toIso8601String(),
    };
  }

  // Migration method from SharedPreferences to SQLite
  Future<void> migrateFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      
      if (jsonString != null) {
        final jsonList = jsonDecode(jsonString) as List<dynamic>;
        final measurementDataList = jsonList.map((json) => MeasurementData.fromJson(json as Map<String, dynamic>)).toList();
        
        // Insert all data into SQLite
        for (final measurementData in measurementDataList) {
          await saveMeasurementData(measurementData);
        }
        
        // Clear SharedPreferences data after successful migration
        await prefs.remove(_storageKey);
        print('Successfully migrated ${measurementDataList.length} measurement records to SQLite');
      }
    } catch (e) {
      print('Error during migration: $e');
    }
  }
}
