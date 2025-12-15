import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Complete Form Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
        ),
      ),
      home: const CompleteFormScreen(),
    );
  }
}

class CompleteFormScreen extends StatefulWidget {
  const CompleteFormScreen({super.key});

  @override
  State<CompleteFormScreen> createState() => _CompleteFormScreenState();
}

class _CompleteFormScreenState extends State<CompleteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Personal Information
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  
  // Demographics
  String? _selectedGender;
  String? _selectedCountry;
  
  // Date & Time
  DateTime? _birthDate;
  TimeOfDay? _preferredTime;
  
  // Skills & Experience
  final List<String> _selectedSkills = [];
  final TextEditingController _experienceController = TextEditingController();
  
  // Hash
  String _md5Hash = '';
  String _sha1Hash = '';
  String _sha256Hash = '';
  String _sha512Hash = '';
  
  // قائمة الدول
  final List<String> _countries = [
    'Select Country',
    'السعودية',
    'مصر',
    'الإمارات',
    'الأردن',
    'لبنان',
    'المغرب',
    'الجزائر',
    'تونس',
    'الكويت',
    'قطر',
    'عُمان',
    'البحرين'
  ];
  
  // قائمة المهارات
  final List<String> _skills = [
    'Flutter',
    'Dart',
    'Firebase',
    'API Integration',
    'State Management',
    'UI/UX Design',
    'Database',
    'Testing',
    'Git',
    'CI/CD'
  ];

  @override
  void initState() {
    super.initState();
    _selectedCountry = _countries[0];
    
    // استمع لتغيرات الباسورد لحساب الـ Hash
    _passwordController.addListener(_calculateHashes);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  // دالة لحساب الـ Hash
  void _calculateHashes() {
    final password = _passwordController.text;
    if (password.isNotEmpty) {
      final bytes = utf8.encode(password);
      
      setState(() {
        _md5Hash = md5.convert(bytes).toString();
        _sha1Hash = sha1.convert(bytes).toString();
        _sha256Hash = sha256.convert(bytes).toString();
        _sha512Hash = sha512.convert(bytes).toString();
      });
    } else {
      setState(() {
        _md5Hash = '';
        _sha1Hash = '';
        _sha256Hash = '';
        _sha512Hash = '';
      });
    }
  }

  // دالة لاختيار التاريخ
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _birthDate) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  // دالة لاختيار الوقت
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _preferredTime) {
      setState(() {
        _preferredTime = picked;
      });
    }
  }

  // دالة لإرسال النموذج
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // جمع جميع البيانات
      final formData = {
        'fullName': _fullNameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'age': _ageController.text,
        'gender': _selectedGender ?? 'Not selected',
        'country': _selectedCountry ?? 'Not selected',
        'birthDate': _birthDate != null 
            ? DateFormat('yyyy-MM-dd').format(_birthDate!)
            : 'Not selected',
        'preferredTime': _preferredTime != null
            ? _preferredTime!.format(context)
            : 'Not selected',
        'experience': _experienceController.text,
        'skills': _selectedSkills.join(', '),
        'passwordHash': {
          'md5': _md5Hash,
          'sha1': _sha1Hash,
          'sha256': _sha256Hash,
          'sha512': _sha512Hash,
        }
      };

      // عرض البيانات في Terminal
      _printToTerminal(formData);

      // عرض البيانات في Dialog
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Form Submitted Successfully'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Data has been saved and printed to terminal.',
                    style: TextStyle(color: Colors.green),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Form Data:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow('Full Name', _fullNameController.text),
                  _buildInfoRow('Email', _emailController.text),
                  _buildInfoRow('Phone', _phoneController.text),
                  _buildInfoRow('Age', _ageController.text),
                  _buildInfoRow('Gender', _selectedGender ?? 'Not selected'),
                  _buildInfoRow('Country', _selectedCountry ?? 'Not selected'),
                  _buildInfoRow('Birth Date', _birthDate != null 
                    ? DateFormat('yyyy-MM-dd').format(_birthDate!)
                    : 'Not selected'),
                  _buildInfoRow('Preferred Time', _preferredTime != null
                    ? _preferredTime!.format(context)
                    : 'Not selected'),
                  _buildInfoRow('Experience', _experienceController.text),
                  _buildInfoRow('Skills', _selectedSkills.join(', ')),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _copyToClipboard(formData);
                },
                child: const Text('Copy to Clipboard'),
              ),
            ],
          );
        },
      );
    }
  }

  // دالة لطباعة البيانات في Terminal
  void _printToTerminal(Map<String, dynamic> data) {
    print('╔══════════════════════════════════════════════════════════╗');
    print('║               FORM DATA SUBMITTED                        ║');
    print('╠══════════════════════════════════════════════════════════╣');
    print('║ Personal Information:                                    ║');
    print('║   Full Name: ${data['fullName']}');
    print('║   Email: ${data['email']}');
    print('║   Phone: ${data['phone']}');
    print('║   Age: ${data['age']}');
    print('╠══════════════════════════════════════════════════════════╣');
    print('║ Demographics:                                            ║');
    print('║   Gender: ${data['gender']}');
    print('║   Country: ${data['country']}');
    print('╠══════════════════════════════════════════════════════════╣');
    print('║ Date & Time:                                             ║');
    print('║   Birth Date: ${data['birthDate']}');
    print('║   Preferred Time: ${data['preferredTime']}');
    print('╠══════════════════════════════════════════════════════════╣');
    print('║ Skills & Experience:                                     ║');
    print('║   Experience: ${data['experience']} years');
    print('║   Skills: ${data['skills']}');
    print('╠══════════════════════════════════════════════════════════╣');
    print('║ Password Hash Values:                                    ║');
    
    final passwordHashes = data['passwordHash'] as Map<String, dynamic>;
    print('║   MD5: ${_truncateHash(passwordHashes['md5'])}');
    print('║   SHA-1: ${_truncateHash(passwordHashes['sha1'])}');
    print('║   SHA-256: ${_truncateHash(passwordHashes['sha256'])}');
    print('║   SHA-512: ${_truncateHash(passwordHashes['sha512'])}');
    
    print('╠══════════════════════════════════════════════════════════╣');
    print('║ Timestamp: ${DateTime.now().toIso8601String()}           ║');
    print('╚══════════════════════════════════════════════════════════╝');
    
    // طباعة JSON كامل (اختياري)
    print('\n📋 JSON Format:');
    print('${JsonEncoder.withIndent('  ').convert(data)}');
  }

  String _truncateHash(String hash) {
    if (hash.length > 20) {
      return '${hash.substring(0, 20)}...';
    }
    return hash;
  }

  // دالة لنسخ البيانات إلى الحافظة
  void _copyToClipboard(Map<String, dynamic> data) {
    final jsonString = JsonEncoder.withIndent('  ').convert(data);
    Clipboard.setData(ClipboardData(text: jsonString));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form data copied to clipboard!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black, fontSize: 14),
          children: [
            TextSpan(
              text: '$title: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Form Example'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personal Information Section
              _buildSectionTitle('Personal Information'),
              
              // Full Name
              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                icon: Icons.person,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Email Address
              _buildTextField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Password
              _buildPasswordField(),
              const SizedBox(height: 16),
              
              // Phone Number
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Age
              _buildTextField(
                controller: _ageController,
                label: 'Age',
                icon: Icons.cake,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  final age = int.tryParse(value);
                  if (age == null || age < 1 || age > 120) {
                    return 'Please enter a valid age (1-120)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              // Demographics Section
              _buildSectionTitle('Demographics'),
              
              // Gender Selection
              _buildDropdown(
                label: 'Select your gender',
                value: _selectedGender,
                items: ['Male', 'Female', 'Other'],
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              // Country Selection
              _buildDropdown(
                label: 'Select your country',
                value: _selectedCountry,
                items: _countries,
                onChanged: (value) {
                  setState(() {
                    _selectedCountry = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              
              // Date & Time Section
              _buildSectionTitle('Date & Time'),
              
              // Birth Date
              _buildDatePicker(),
              const SizedBox(height: 16),
              
              // Preferred Time
              _buildTimePicker(),
              const SizedBox(height: 24),
              
              // Skills & Experience Section
              _buildSectionTitle('Skills & Experience'),
              
              // Skills Selection
              _buildSkillsSelection(),
              const SizedBox(height: 16),
              
              // Experience
              _buildTextField(
                controller: _experienceController,
                label: 'Years of Experience',
                icon: Icons.work,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your experience';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              
              // Hash Section
              _buildSectionTitle('Hash Values'),
              _buildHashDisplay(),
              
              // Terminal Preview
              _buildTerminalPreview(),
              
              // Submit Button
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Submit Form & Print to Terminal',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _passwordController,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock),
          ),
          obscureText: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your password';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
            }
            return null;
          },
        ),
        if (_passwordController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Password Strength: ${_calculatePasswordStrength(_passwordController.text)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.green,
              ),
            ),
          ),
      ],
    );
  }

  String _calculatePasswordStrength(String password) {
    if (password.length < 6) return 'Weak';
    if (password.length < 8) return 'Medium';
    
    bool hasUpper = password.contains(RegExp(r'[A-Z]'));
    bool hasLower = password.contains(RegExp(r'[a-z]'));
    bool hasDigit = password.contains(RegExp(r'[0-9]'));
    bool hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    
    int score = 0;
    if (hasUpper) score++;
    if (hasLower) score++;
    if (hasDigit) score++;
    if (hasSpecial) score++;
    
    if (score >= 3 && password.length >= 8) return 'Strong';
    if (score >= 2) return 'Medium';
    return 'Weak';
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: label.contains('gender') 
          ? const Icon(Icons.transgender)
          : const Icon(Icons.location_on),
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty || value == items[0]) {
          return 'Please select a $label';
        }
        return null;
      },
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Birth Date',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _birthDate != null
                  ? DateFormat('yyyy-MM-dd').format(_birthDate!)
                  : 'Select birth date',
              style: TextStyle(
                color: _birthDate != null ? Colors.black : Colors.grey,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return InkWell(
      onTap: () => _selectTime(context),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Preferred Time',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.access_time),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _preferredTime != null
                  ? _preferredTime!.format(context)
                  : 'Select preferred time',
              style: TextStyle(
                color: _preferredTime != null ? Colors.black : Colors.grey,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select your skills:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _skills.map((skill) {
            final isSelected = _selectedSkills.contains(skill);
            return FilterChip(
              label: Text(skill),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedSkills.add(skill);
                  } else {
                    _selectedSkills.remove(skill);
                  }
                });
              },
              selectedColor: Colors.blue.withOpacity(0.2),
              checkmarkColor: Colors.blue,
            );
          }).toList(),
        ),
        if (_selectedSkills.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Selected: ${_selectedSkills.join(', ')}',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.green,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHashDisplay() {
    return Card(
      color: Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHashRow('MD5 (32-bit)', _md5Hash),
            _buildHashRow('SHA-1', _sha1Hash),
            _buildHashRow('SHA-256', _sha256Hash),
            _buildHashRow('SHA-512', _sha512Hash),
          ],
        ),
      ),
    );
  }

  Widget _buildHashRow(String title, String hash) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          SelectableText(
            hash.isNotEmpty ? hash : 'Enter password to generate hash',
            style: TextStyle(
              fontSize: 12,
              color: hash.isNotEmpty ? Colors.blue : Colors.grey,
              fontFamily: 'Monospace',
            ),
            maxLines: 1,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildTerminalPreview() {
    return Card(
      elevation: 3,
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.terminal, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Text(
                  'Terminal Preview',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              color: Colors.black,
              padding: const EdgeInsets.all(8),
              child: Text(
                _getTerminalPreview(),
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Monospace',
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Data will be printed to terminal when form is submitted',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTerminalPreview() {
    if (_fullNameController.text.isEmpty) {
      return 'No data yet... Fill the form to see preview';
    }
    
    return '''
╔═══════════════════════════════════════════
║ FORM DATA PREVIEW                        
╠═══════════════════════════════════════════
║ Name: ${_fullNameController.text}
║ Email: ${_emailController.text}
║ Phone: ${_phoneController.text}
║ Age: ${_ageController.text}
║ Gender: ${_selectedGender ?? 'Not selected'}
║ Country: ${_selectedCountry ?? 'Not selected'}
╚═══════════════════════════════════════════
    ''';
  }
}