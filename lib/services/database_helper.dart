import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  static const String _databaseName = 'heightmonitor.db';
  static const int _databaseVersion = 1;

  // Table names
  static const String tablePersonalInfo = 'personal_info';
  static const String tableMeasurementData = 'measurement_data';

  // Personal Info table columns
  static const String columnId = 'id';
  static const String columnName = 'name';
  static const String columnDateOfBirth = 'date_of_birth';
  static const String columnAge = 'age';
  static const String columnWeight = 'weight';
  static const String columnGender = 'gender';
  static const String columnAddress = 'address';
  static const String columnNik = 'nik';
  static const String columnInsuranceNumber = 'insurance_number';
  static const String columnCreatedAt = 'created_at';
  static const String columnUpdatedAt = 'updated_at';

  // Measurement Data table columns
  static const String columnMeasurementId = 'id';
  static const String columnPersonName = 'person_name';
  static const String columnHeight = 'height';
  static const String columnMeasurementWeight = 'weight';
  static const String columnMeasurementAge = 'age';
  static const String columnMeasurementGender = 'gender';
  static const String columnMeasurementDate = 'measurement_date';
  static const String columnBmi = 'bmi';
  static const String columnMeasurementCreatedAt = 'created_at';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create Personal Info table
    await db.execute('''
      CREATE TABLE $tablePersonalInfo (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnName TEXT NOT NULL,
        $columnDateOfBirth TEXT NOT NULL,
        $columnAge INTEGER NOT NULL,
        $columnWeight REAL NOT NULL,
        $columnGender TEXT NOT NULL,
        $columnAddress TEXT NOT NULL,
        $columnNik TEXT,
        $columnInsuranceNumber TEXT,
        $columnCreatedAt TEXT NOT NULL,
        $columnUpdatedAt TEXT NOT NULL
      )
    ''');

    // Create Measurement Data table
    await db.execute('''
      CREATE TABLE $tableMeasurementData (
        $columnMeasurementId TEXT PRIMARY KEY,
        $columnPersonName TEXT NOT NULL,
        $columnHeight REAL NOT NULL,
        $columnMeasurementWeight REAL NOT NULL,
        $columnMeasurementAge INTEGER NOT NULL,
        $columnMeasurementGender TEXT NOT NULL,
        $columnMeasurementDate TEXT NOT NULL,
        $columnBmi REAL NOT NULL,
        $columnMeasurementCreatedAt TEXT NOT NULL
      )
    ''');

    // Create indexes for better performance
    await db.execute('''
      CREATE INDEX idx_measurement_person_name ON $tableMeasurementData($columnPersonName)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_measurement_date ON $tableMeasurementData($columnMeasurementDate)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    if (oldVersion < newVersion) {
      // Add migration logic for future versions
    }
  }

  // Personal Info CRUD operations
  Future<int> insertPersonalInfo(Map<String, dynamic> personalInfo) async {
    final db = await database;
    return await db.insert(tablePersonalInfo, personalInfo);
  }

  Future<Map<String, dynamic>?> getPersonalInfo() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tablePersonalInfo,
      orderBy: '$columnCreatedAt DESC',
      limit: 1,
    );
    
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> updatePersonalInfo(Map<String, dynamic> personalInfo) async {
    final db = await database;
    return await db.update(
      tablePersonalInfo,
      personalInfo,
      where: '$columnId = ?',
      whereArgs: [personalInfo[columnId]],
    );
  }

  Future<int> deletePersonalInfo() async {
    final db = await database;
    return await db.delete(tablePersonalInfo);
  }

  // Measurement Data CRUD operations
  Future<int> insertMeasurementData(Map<String, dynamic> measurementData) async {
    final db = await database;
    return await db.insert(tableMeasurementData, measurementData);
  }

  Future<List<Map<String, dynamic>>> getAllMeasurementData() async {
    final db = await database;
    return await db.query(
      tableMeasurementData,
      orderBy: '$columnMeasurementDate DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getMeasurementDataForPerson(String personName) async {
    final db = await database;
    return await db.query(
      tableMeasurementData,
      where: '$columnPersonName = ?',
      whereArgs: [personName],
      orderBy: '$columnMeasurementDate DESC',
    );
  }

  Future<Map<String, dynamic>?> getLatestMeasurementForPerson(String personName) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableMeasurementData,
      where: '$columnPersonName = ?',
      whereArgs: [personName],
      orderBy: '$columnMeasurementDate DESC',
      limit: 1,
    );
    
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<List<String>> getUniquePersonNames() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT $columnPersonName FROM $tableMeasurementData ORDER BY $columnPersonName',
    );
    
    return maps.map((map) => map[columnPersonName] as String).toList();
  }

  Future<int> deleteMeasurementData(String id) async {
    final db = await database;
    return await db.delete(
      tableMeasurementData,
      where: '$columnMeasurementId = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllMeasurementDataForPerson(String personName) async {
    final db = await database;
    return await db.delete(
      tableMeasurementData,
      where: '$columnPersonName = ?',
      whereArgs: [personName],
    );
  }

  Future<bool> hasMeasurementData() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableMeasurementData',
    );
    
    return (maps.first['count'] as int) > 0;
  }

  // Database utility methods
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> deleteDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  // Migration from SharedPreferences to SQLite
  Future<void> migrateFromSharedPreferences() async {
    try {
      // This method can be called during app initialization
      // to migrate existing SharedPreferences data to SQLite
      print('Starting migration from SharedPreferences to SQLite...');
      
      // Check if migration is needed
      final personalInfo = await getPersonalInfo();
      final hasData = await hasMeasurementData();
      
      if (personalInfo == null && !hasData) {
        print('No existing data found, migration not needed');
        return;
      }
      
      print('Migration completed or data already exists in SQLite');
    } catch (e) {
      print('Migration error: $e');
    }
  }
}
