// ignore_for_file: deprecated_member_use, duplicate_ignore

import 'package:flutter/material.dart';
import '../models/measurement_data.dart';
import '../services/measurement_data_service.dart';
import '../utils/app_utils.dart';

class MeasurementDataPage extends StatefulWidget {
  const MeasurementDataPage({super.key});

  @override
  State<MeasurementDataPage> createState() => _MeasurementDataPageState();
}

class _MeasurementDataPageState extends State<MeasurementDataPage> {
  final MeasurementDataService _measurementDataService = MeasurementDataService();
  
  List<MeasurementData> _allMeasurementData = [];
  List<String> _uniquePersonNames = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeasurementData();
  }

  Future<void> _loadMeasurementData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final measurementData = await _measurementDataService.getAllMeasurementData();
      final personNames = await _measurementDataService.getUniquePersonNames();

      if (mounted) {
        setState(() {
          _allMeasurementData = measurementData;
          _uniquePersonNames = personNames;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        AppUtils.showErrorPopup(context, 'Error loading measurement data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFFFAFEFF), // Light white
              Color(0xFFE3F2FD), // Light blue
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF1D3557),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'MEASUREMENT DATA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1D3557),
                        ),
                      )
                    : _allMeasurementData.isEmpty
                        ? _buildEmptyState()
                        : _buildMeasurementDataList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.straighten,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No measurement data yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start measuring your height to see data here',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementDataList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _uniquePersonNames.length,
      itemBuilder: (context, index) {
        final personName = _uniquePersonNames[index];
        final personMeasurements = _allMeasurementData
            .where((data) => data.personName.toLowerCase().trim() == personName.toLowerCase().trim())
            .toList();
        
        // Sort by date (newest first)
        personMeasurements.sort((a, b) => b.measurementDate.compareTo(a.measurementDate));
        
        return _buildPersonMeasurementCard(personName, personMeasurements);
      },
    );
  }

  Widget _buildPersonMeasurementCard(String personName, List<MeasurementData> measurements) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header - Person Name (Dark Blue)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1D3557),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Text(
              personName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          // Body - Measurements (Light Green)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E8), // Light green
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: measurements.map((measurement) => 
                _buildMeasurementItem(measurement)
              ).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementItem(MeasurementData measurement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Date row with delete button
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 20,
                color: Color(0xFF1D3557),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${measurement.measurementDate.day.toString().padLeft(2, '0')}/${measurement.measurementDate.month.toString().padLeft(2, '0')}/${measurement.measurementDate.year}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D3557),
                  ),
                ),
              ),
              // Delete button
              IconButton(
                onPressed: () => _showDeleteConfirmation(measurement),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 24,
                ),
                tooltip: 'Delete measurement',
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Height and Details row
          Row(
            children: [
              // Left section - Height
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Height (cm)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF666666),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      measurement.height.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1D3557),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Right section - Gender, Weight, Age, BMI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gender, Weight, Age row
                    Row(
                      children: [
                        Icon(
                          measurement.gender.toLowerCase() == 'male' 
                              ? Icons.male 
                              : Icons.female,
                          size: 20,
                          color: measurement.gender.toLowerCase() == 'male'
                              ? const Color(0xFF2196F3)
                              : const Color(0xFFE91E63),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${measurement.weight.toStringAsFixed(0)}kg',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1D3557),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '${measurement.age} y.o',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1D3557),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // BMI section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BMI (kg/m²)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          measurement.bmi.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1D3557),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(MeasurementData measurement) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF457B9D),
              onPrimary: Colors.white,
            ),
          ),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Delete Measurement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1D3557),
              ),
              textAlign: TextAlign.center,
            ),
            content: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Are you sure you want to delete this measurement?',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF666666),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Date: ${measurement.measurementDate.day.toString().padLeft(2, '0')}/${measurement.measurementDate.month.toString().padLeft(2, '0')}/${measurement.measurementDate.year}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1D3557),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Height: ${measurement.height.toStringAsFixed(1)} cm',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Weight: ${measurement.weight.toStringAsFixed(0)} kg',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This action cannot be undone.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _deleteMeasurement(measurement);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF457B9D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Delete',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteMeasurement(MeasurementData measurement) async {
    try {
      final success = await _measurementDataService.deleteMeasurementData(measurement.id);
      
      if (success) {
        // Show success message
        AppUtils.showSuccessPopup(context, 'Measurement deleted successfully');
        
        // Reload the data to update the UI
        await _loadMeasurementData();
      } else {
        AppUtils.showErrorPopup(context, 'Failed to delete measurement');
      }
    } catch (e) {
      AppUtils.showErrorPopup(context, 'Error deleting measurement: $e');
    }
  }
}
