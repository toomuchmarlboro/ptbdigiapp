import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/personal_info.dart';
import '../services/personal_info_service.dart';

class PersonalInfoPage extends StatefulWidget {
  final PersonalInfo? existingInfo;
  
  const PersonalInfoPage({super.key, this.existingInfo});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _addressController = TextEditingController();
  final _nikController = TextEditingController();
  final _insuranceController = TextEditingController();
  
  DateTime? _selectedDate;
  String? _selectedGender;
  
  late final PersonalInfoService _personalInfoService;
  bool _isEditing = false;
  
  @override
  void initState() {
    super.initState();
    _personalInfoService = PersonalInfoService();
    _loadExistingData();
  }
  
  void _loadExistingData() {
    if (widget.existingInfo != null) {
      setState(() {
        _isEditing = true;
        _nameController.text = widget.existingInfo!.name;
        _selectedDate = widget.existingInfo!.dateOfBirth;
        _ageController.text = widget.existingInfo!.age.toString();
        _weightController.text = widget.existingInfo!.weight.toString();
        _selectedGender = widget.existingInfo!.gender;
        _addressController.text = widget.existingInfo!.address;
        _nikController.text = widget.existingInfo!.nik ?? '';
        _insuranceController.text = widget.existingInfo!.insuranceNumber ?? '';
      });
    } else {
      setState(() {
        _isEditing = false;
      });
    }
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _addressController.dispose();
    _nikController.dispose();
    _insuranceController.dispose();
    super.dispose();
  }

  void _calculateAge() {
    if (_selectedDate != null) {
      final now = DateTime.now();
      int age = now.year - _selectedDate!.year;
      if (now.month < _selectedDate!.month || 
          (now.month == _selectedDate!.month && now.day < _selectedDate!.day)) {
        age--;
      }
      _ageController.text = age.toString();
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 6570)), // 18 years ago
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF457B9D),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _calculateAge();
    }
  }

  Future<void> _saveData() async {
    // Check if date of birth is selected
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Check if gender is selected
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your gender'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (_formKey.currentState!.validate()) {
      try {
        // Create PersonalInfo object
        final personalInfo = PersonalInfo(
          name: _nameController.text.trim(),
          dateOfBirth: _selectedDate!,
          age: int.parse(_ageController.text),
          weight: double.parse(_weightController.text),
          gender: _selectedGender!,
          address: _addressController.text.trim(),
          nik: _nikController.text.trim().isEmpty ? null : _nikController.text.trim(),
          insuranceNumber: _insuranceController.text.trim().isEmpty ? null : _insuranceController.text.trim(),
          createdAt: _isEditing ? widget.existingInfo!.createdAt : DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Check if this is a new person (different name)
        if (_isEditing && widget.existingInfo != null) {
          final existingInfo = await _personalInfoService.getPersonalInfo();
          if (existingInfo != null && 
              existingInfo.name.toLowerCase().trim() != personalInfo.name.toLowerCase().trim()) {
            // Different name - treat as new person
            await _personalInfoService.deletePersonalInfo();
            await _personalInfoService.savePersonalInfo(personalInfo);
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('New person data saved successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            // Same name - update existing data
            await _personalInfoService.updatePersonalInfo(personalInfo);
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Personal information updated successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          // New data
          await _personalInfoService.savePersonalInfo(personalInfo);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Personal information saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Navigate to main page
        Navigator.of(context).pushReplacementNamed('/main');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Group 14.png'),
            fit: BoxFit.cover,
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
                    Expanded(
                      child: Text(
                        _isEditing ? 'EDIT PERSONAL INFORMATION' : 'PERSONAL INFORMATION',
                        style: const TextStyle(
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
              
              // Form with scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Large image at the top of the form
                        Container(
                          padding: const EdgeInsets.all(20),
                          child: Image.asset(
                            'assets/images/image 10.png',
                            height: 200,
                            fit: BoxFit.contain,
                          ),
                        ),
                        
                        // Name field
                        _buildInputField(
                          controller: _nameController,
                          icon: Icons.person,
                          label: 'Name',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Date of Birth field
                        _buildDateField(),
                        
                        const SizedBox(height: 16),
                        
                        // Age field
                        _buildInputField(
                          controller: _ageController,
                          icon: Icons.calendar_today,
                          label: 'Age',
                          readOnly: true,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Age is required';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Weight field
                        _buildInputField(
                          controller: _weightController,
                          icon: Icons.monitor_weight,
                          label: 'Known Weight (kg)',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Weight is required';
                            }
                            final weight = double.tryParse(value);
                            if (weight == null || weight <= 0 || weight > 500) {
                              return 'Please enter a valid weight';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Gender field
                        _buildGenderField(),
                        
                        const SizedBox(height: 16),
                        
                        // Address field
                        _buildInputField(
                          controller: _addressController,
                          icon: Icons.location_on,
                          label: 'Address',
                          maxLines: 3,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Address is required';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // NIK field
                        _buildInputField(
                          controller: _nikController,
                          icon: Icons.badge,
                          label: 'NIK',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(16),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Insurance field
                        _buildInputField(
                          controller: _insuranceController,
                          icon: Icons.medical_services,
                          label: 'Insurance Number',
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Save Data button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _saveData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1D3557), // Dark blue to match header
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              _isEditing ? 'UPDATE DATA' : 'SAVE DATA',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    bool readOnly = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon container - height will match the content
            Container(
              width: 60,
              decoration: const BoxDecoration(
                color: Color(0xFF1D3557),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
            
            // Input field
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: TextFormField(
                  controller: controller,
                  readOnly: readOnly,
                  keyboardType: keyboardType,
                  inputFormatters: inputFormatters,
                  maxLines: maxLines,
                  validator: validator,
                  decoration: InputDecoration(
                    labelText: label,
                    border: InputBorder.none,
                    labelStyle: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 14,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon container - height will match the content
            Container(
              width: 60,
              decoration: const BoxDecoration(
                color: Color(0xFF1D3557),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: Center(
                child: const Icon(
                  Icons.calendar_today,
                  size: 30,
                  color: Colors.white,
                ),
              ),
            ),
            
            // Date field
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      _selectedDate != null
                          ? '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}'
                          : 'Date of Birth (e.g 17/08/2003)',
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedDate != null
                            ? const Color(0xFF333333)
                            : const Color(0xFF999999),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Male side
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedGender = 'male';
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: _selectedGender == 'male' 
                          ? const Color(0xFF81C784) // Light teal when selected
                          : const Color(0xFFE0E0E0), // Light gray when not selected
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        bottomLeft: Radius.circular(30),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.male,
                        size: 24,
                        color: _selectedGender == 'male'
                            ? const Color(0xFF1D3557) // Dark blue when selected
                            : const Color(0xFF9E9E9E), // Gray when not selected
                      ),
                    ),
                  ),
                ),
              ),
              // Female side
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedGender = 'female';
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: _selectedGender == 'female'
                          ? const Color(0xFFF48FB1) // Pink when selected
                          : const Color(0xFFE0E0E0), // Light gray when not selected
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(30),
                        bottomRight: Radius.circular(30),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.female,
                        size: 24,
                        color: _selectedGender == 'female'
                            ? const Color(0xFF1D3557) // Dark blue when selected
                            : const Color(0xFF9E9E9E), // Gray when not selected
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
