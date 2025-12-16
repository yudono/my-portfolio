import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/portfolio_provider.dart';
import '../models/user.dart';
import '../models/experience.dart';
import '../models/education.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Basic Info Form
  final _basicFormKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;
  late TextEditingController _genderController;
  late TextEditingController _hobbyController;
  late TextEditingController _bioController;
  String? _imagePath;

  // Experience & Education
  List<Experience> _tempExperiences = [];
  List<Education> _tempEducations = [];

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    final user = Provider.of<AuthProvider>(context, listen: false).currentUser!;
    final portfolio = Provider.of<PortfolioProvider>(context, listen: false);

    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    _dobController = TextEditingController(text: user.dob);
    _genderController = TextEditingController(text: user.gender);
    _hobbyController = TextEditingController(text: user.hobby);
    _bioController = TextEditingController(text: user.bio);
    _imagePath = user.photoPath;

    _tempExperiences = List.from(portfolio.experiences);
    _tempEducations = List.from(portfolio.educations);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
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

  Future<void> _saveAll() async {
    if (!_basicFormKey.currentState!.validate()) {
      _tabController.animateTo(0);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please check Basic Info')));
      return;
    }

    setState(() => _isSaving = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final portfolio = Provider.of<PortfolioProvider>(context, listen: false);
    final user = auth.currentUser!;

    try {
      // 1. Update basic info (User)
      final updatedUser = User(
        id: user.id,
        name: _nameController.text,
        email: _emailController.text,
        dob: _dobController.text,
        gender: _genderController.text,
        hobby: _hobbyController.text,
        bio: _bioController.text,
        photoPath: _imagePath,
        password: user.password,
      );

      await portfolio.updateBasicInfo(updatedUser);
      await auth.login(
        updatedUser.email,
        updatedUser.password,
      ); // Refresh user in auth

      // 2. Update Experience & Education
      // Important: Use transaction-safe methods now
      await portfolio.saveExperiences(user.id!, _tempExperiences);
      await portfolio.saveEducations(user.id!, _tempEducations);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile Updated!')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // --- ADD/EDIT Experience Dialog ---
  void _editExperience({Experience? exp, int? index}) {
    final companyController = TextEditingController(
      text: exp?.companyName ?? '',
    );
    final yearsController = TextEditingController(text: exp?.years ?? '');
    final descController = TextEditingController(text: exp?.description ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          exp == null ? 'Add Experience' : 'Edit Experience',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: companyController,
              decoration: const InputDecoration(
                labelText: 'Company',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: yearsController,
              decoration: const InputDecoration(
                labelText: 'Years',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newExp = Experience(
                userId: 0,
                companyName: companyController.text,
                years: yearsController.text,
                description: descController.text,
              );
              setState(() {
                if (index != null) {
                  _tempExperiences[index] = newExp;
                } else {
                  _tempExperiences.add(newExp);
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // --- ADD/EDIT Education Dialog ---
  void _editEducation({Education? edu, int? index}) {
    final schoolController = TextEditingController(text: edu?.schoolName ?? '');
    final yearsController = TextEditingController(text: edu?.years ?? '');
    final degreeController = TextEditingController(text: edu?.degree ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          edu == null ? 'Add Education' : 'Edit Education',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: schoolController,
              decoration: const InputDecoration(
                labelText: 'School',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: yearsController,
              decoration: const InputDecoration(
                labelText: 'Years',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: degreeController,
              decoration: const InputDecoration(
                labelText: 'Degree',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newEdu = Education(
                userId: 0,
                schoolName: schoolController.text,
                years: yearsController.text,
                degree: degreeController.text,
              );
              setState(() {
                if (index != null) {
                  _tempEducations[index] = newEdu;
                } else {
                  _tempEducations.add(newEdu);
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check, color: Color(0xFF03DAC6)),
              onPressed: _saveAll,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFBB86FC),
          labelColor: const Color(0xFFBB86FC),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Basic Info'),
            Tab(text: 'Experience'),
            Tab(text: 'Education'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Basic Info
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _basicFormKey,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFF2C2C2C),
                      backgroundImage: _imagePath != null
                          ? FileImage(File(_imagePath!))
                          : null,
                      child: _imagePath == null
                          ? const Icon(
                              Icons.add_a_photo,
                              size: 40,
                              color: Color(0xFFBB86FC),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTextField(_nameController, 'Name'),
                  _buildTextField(_emailController, 'Email'),
                  _buildTextField(_dobController, 'DOB'),
                  _buildTextField(_genderController, 'Gender'),
                  _buildTextField(_hobbyController, 'Hobby'),
                  _buildTextField(_bioController, 'Bio', maxLines: 4),
                ],
              ),
            ),
          ),

          // 2. Experience
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_tempExperiences.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      "No experience added",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ..._tempExperiences.asMap().entries.map((entry) {
                final index = entry.key;
                final exp = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      exp.companyName,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      exp.years,
                      style: const TextStyle(color: Color(0xFF03DAC6)),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.grey),
                          onPressed: () =>
                              _editExperience(exp: exp, index: index),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            setState(() {
                              _tempExperiences.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Experience'),
                onPressed: () => _editExperience(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C2C2C),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          // 3. Education
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_tempEducations.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      "No education added",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ..._tempEducations.asMap().entries.map((entry) {
                final index = entry.key;
                final edu = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      edu.schoolName,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      edu.years,
                      style: const TextStyle(color: Color(0xFFBB86FC)),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.grey),
                          onPressed: () =>
                              _editEducation(edu: edu, index: index),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.redAccent,
                          ),
                          onPressed: () {
                            setState(() {
                              _tempEducations.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Education'),
                onPressed: () => _editEducation(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C2C2C),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFF2C2C2C),
        ),
        maxLines: maxLines,
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
    );
  }
}
