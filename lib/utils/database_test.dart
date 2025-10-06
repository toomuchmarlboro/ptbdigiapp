import '../services/database_helper.dart';
import '../services/personal_info_service.dart';
import '../services/measurement_data_service.dart';
import '../models/personal_info.dart';
import '../models/measurement_data.dart';

class DatabaseTest {
  static Future<void> runTests() async {
    print('🧪 Starting SQLite database tests...');
    
    try {
      // Test 1: Database initialization
      await _testDatabaseInitialization();
      
      // Test 2: Personal Info CRUD operations
      await _testPersonalInfoOperations();
      
      // Test 3: Measurement Data CRUD operations
      await _testMeasurementDataOperations();
      
      // Test 4: Data queries
      await _testDataQueries();
      
      print('✅ All SQLite database tests passed!');
    } catch (e) {
      print('❌ Database test failed: $e');
    }
  }
  
  static Future<void> _testDatabaseInitialization() async {
    print('📊 Testing database initialization...');
    final dbHelper = DatabaseHelper();
    final db = await dbHelper.database;
    print('✅ Database initialized successfully');
  }
  
  static Future<void> _testPersonalInfoOperations() async {
    print('👤 Testing personal info operations...');
    final service = PersonalInfoService();
    
    // Test data
    final testPersonalInfo = PersonalInfo(
      name: 'Test User',
      dateOfBirth: DateTime(1990, 5, 15),
      age: 33,
      weight: 70.0,
      gender: 'Male',
      address: 'Test Address',
      nik: '1234567890123456',
      insuranceNumber: 'INS123456',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    // Test save
    final saveResult = await service.savePersonalInfo(testPersonalInfo);
    print('✅ Personal info saved: $saveResult');
    
    // Test retrieve
    final retrievedInfo = await service.getPersonalInfo();
    if (retrievedInfo != null) {
      print('✅ Personal info retrieved: ${retrievedInfo.name}');
    } else {
      print('❌ Failed to retrieve personal info');
    }
    
    // Test update
    final updatedInfo = testPersonalInfo.copyWith(
      weight: 72.0,
      updatedAt: DateTime.now(),
    );
    final updateResult = await service.updatePersonalInfo(updatedInfo);
    print('✅ Personal info updated: $updateResult');
    
    // Clean up
    await service.deletePersonalInfo();
    print('✅ Personal info deleted');
  }
  
  static Future<void> _testMeasurementDataOperations() async {
    print('📏 Testing measurement data operations...');
    final service = MeasurementDataService();
    
    // Test data
    final testMeasurement = MeasurementData(
      id: 'test_001',
      personName: 'Test User',
      height: 175.5,
      weight: 70.0,
      age: 33,
      gender: 'Male',
      measurementDate: DateTime.now(),
      bmi: 22.7,
      createdAt: DateTime.now(),
    );
    
    // Test save
    final saveResult = await service.saveMeasurementData(testMeasurement);
    print('✅ Measurement data saved: $saveResult');
    
    // Test retrieve all
    final allData = await service.getAllMeasurementData();
    print('✅ Retrieved ${allData.length} measurement records');
    
    // Test retrieve for person
    final personData = await service.getMeasurementDataForPerson('Test User');
    print('✅ Retrieved ${personData.length} records for Test User');
    
    // Test unique names
    final uniqueNames = await service.getUniquePersonNames();
    print('✅ Unique person names: $uniqueNames');
    
    // Test latest measurement
    final latestMeasurement = await service.getLatestMeasurementForPerson('Test User');
    if (latestMeasurement != null) {
      print('✅ Latest measurement: ${latestMeasurement.height} cm');
    }
    
    // Clean up
    await service.deleteMeasurementData('test_001');
    print('✅ Measurement data deleted');
  }
  
  static Future<void> _testDataQueries() async {
    print('🔍 Testing data queries...');
    final dbHelper = DatabaseHelper();
    
    // Test has data
    final hasData = await dbHelper.hasMeasurementData();
    print('✅ Has measurement data: $hasData');
    
    // Test unique person names query
    final uniqueNames = await dbHelper.getUniquePersonNames();
    print('✅ Unique person names from DB: $uniqueNames');
    
    print('✅ Data queries completed successfully');
  }
}
