import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../models/user.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _genderController = TextEditingController();
  final _hobbyController = TextEditingController();
  final _bioController = TextEditingController();

  String? _imagePath;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _hobbyController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFBB86FC),
              onPrimary: Colors.black,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    if (_isLogin) {
      final success = await auth.login(
        _emailController.text,
        _passwordController.text,
      );
      if (!success) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: const Text('Invalid credentials'),
            backgroundColor: Colors.red.shade800,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (_imagePath == null) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: const Text('Please select a photo'),
            backgroundColor: Colors.red.shade800,
          ),
        );
        return;
      }

      final newUser = User(
        name: _nameController.text,
        email: _emailController.text,
        dob: _dobController.text,
        gender: _genderController.text,
        hobby: _hobbyController.text,
        bio: _bioController.text,
        photoPath: _imagePath,
        password: _passwordController.text,
      );

      final success = await auth.register(newUser);
      if (!success) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: const Text('Registration failed (Email might exist)'),
            backgroundColor: Colors.red.shade800,
          ),
        );
      } else {
        // Auto login after register
        await auth.login(newUser.email, newUser.password);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF121212), Color(0xFF1E1E1E)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.code, size: 64, color: Color(0xFFBB86FC)),
                const SizedBox(height: 16),
                Text(
                  _isLogin ? 'Welcome Back' : 'Create Account',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  color: const Color(0xFF1E1E1E), // Surface color
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (!_isLogin) ...[
                            GestureDetector(
                              onTap: _pickImage,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: const Color(0xFF2C2C2C),
                                backgroundImage: _imagePath != null
                                    ? FileImage(File(_imagePath!))
                                    : null,
                                child: _imagePath == null
                                    ? const Icon(
                                        Icons.add_a_photo,
                                        size: 30,
                                        color: Color(0xFFBB86FC),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 24),
                            _buildTextField(
                              _nameController,
                              'Name',
                              Icons.person,
                            ),
                          ],
                          _buildTextField(
                            _emailController,
                            'Email',
                            Icons.email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          _buildTextField(
                            _passwordController,
                            'Password',
                            Icons.lock,
                            obscureText: true,
                          ),
                          if (!_isLogin) ...[
                            _buildTextField(
                              _dobController,
                              'Date of Birth',
                              Icons.calendar_today,
                              readOnly: true,
                              onTap: () => _selectDate(context),
                            ),
                            _buildTextField(
                              _genderController,
                              'Gender',
                              Icons.wc,
                            ),
                            _buildTextField(
                              _hobbyController,
                              'Hobby',
                              Icons.sports_esports,
                            ),
                            _buildTextField(
                              _bioController,
                              'Short Bio',
                              Icons.description,
                              maxLines: 3,
                            ),
                          ],
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed:
                                  Provider.of<AuthProvider>(context).isLoading
                                  ? null
                                  : _submit,
                              child:
                                  Provider.of<AuthProvider>(context).isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.black,
                                    )
                                  : Text(_isLogin ? 'LOGIN' : 'REGISTER'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isLogin = !_isLogin;
                              });
                            },
                            child: Text(
                              _isLogin
                                  ? 'No account? Create one'
                                  : 'Already have an account? Login',
                              style: const TextStyle(color: Color(0xFFBB86FC)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscureText = false,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFF2C2C2C),
          labelStyle: const TextStyle(color: Colors.grey),
        ),
        obscureText: obscureText,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
        validator: (value) => value!.isEmpty ? 'Required' : null,
      ),
    );
  }
}
