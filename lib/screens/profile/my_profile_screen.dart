import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:messsge/providers/auth_provider.dart';
import 'package:messsge/providers/user_provider.dart';
import 'package:messsge/widgets/user_avatar.dart';
import 'package:messsge/widgets/custom_button.dart';
import 'package:messsge/widgets/custom_text_field.dart';
import 'package:messsge/core/utils/validators.dart';
import 'package:messsge/core/constants/constants.dart';
import 'package:messsge/auth/phone_auth_screen.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String _selectedGender = AppConstants.genderOptions[0];
  DateTime _selectedDob = DateTime.now().subtract(
    const Duration(days: 365 * 20),
  );
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.userModel;

    if (user != null) {
      _nameController.text = user.name;
      _ageController.text = user.age.toString();
      _selectedGender = user.gender;
      _selectedDob = user.dob;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Select your date of birth',
    );

    if (picked != null && picked != _selectedDob) {
      setState(() {
        _selectedDob = picked;
        final age = DateTime.now().year - picked.year;
        _ageController.text = age.toString();
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();

    if (authProvider.currentUserId == null) return;

    final updates = {
      'name': _nameController.text.trim(),
      'age': int.parse(_ageController.text.trim()),
      'gender': _selectedGender,
      'dob': _selectedDob,
    };

    await userProvider.updateUserProfile(authProvider.currentUserId!, updates);

    if (userProvider.error == null) {
      // Reload user profile
      await authProvider.loadUserProfile(authProvider.currentUserId!);

      setState(() {
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(userProvider.error!)));
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const PhoneAuthScreen()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.deleteAccount();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const PhoneAuthScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.userModel;

          if (user == null) {
            return const Center(child: Text('Loading...'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Avatar
                  UserAvatar(name: user.name, radius: 60),
                  const SizedBox(height: 24),

                  // Phone Number (non-editable)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text('Phone Number'),
                      subtitle: Text(user.phone),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Editable Fields
                  if (_isEditing) ...[
                    CustomTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      prefixIcon: const Icon(Icons.person),
                      validator: Validators.validateName,
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _ageController,
                      label: 'Age',
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.cake),
                      validator: Validators.validateAge,
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        prefixIcon: Icon(Icons.wc),
                      ),
                      items: AppConstants.genderOptions.map((gender) {
                        return DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedGender = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    InkWell(
                      onTap: _selectDateOfBirth,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date of Birth',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          '${_selectedDob.day}/${_selectedDob.month}/${_selectedDob.year}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Save and Cancel Buttons
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Cancel',
                            onPressed: () {
                              _loadUserData();
                              setState(() {
                                _isEditing = false;
                              });
                            },
                            isOutlined: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Consumer<UserProvider>(
                            builder: (context, userProvider, _) {
                              return CustomButton(
                                text: 'Save',
                                onPressed: _saveProfile,
                                isLoading: userProvider.isLoading,
                                icon: Icons.check,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Display-only fields
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildInfoRow(Icons.person, 'Name', user.name),
                            const Divider(),
                            _buildInfoRow(
                              Icons.cake,
                              'Age',
                              '${user.age} years',
                            ),
                            const Divider(),
                            _buildInfoRow(Icons.wc, 'Gender', user.gender),
                            const Divider(),
                            _buildInfoRow(
                              Icons.calendar_today,
                              'Date of Birth',
                              '${user.dob.day}/${user.dob.month}/${user.dob.year}',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Logout Button
                  CustomButton(
                    text: 'Logout',
                    onPressed: _logout,
                    isOutlined: true,
                    icon: Icons.logout,
                  ),
                  const SizedBox(height: 16),

                  // Delete Account Button
                  CustomButton(
                    text: 'Delete Account',
                    onPressed: _deleteAccount,
                    isOutlined: true,
                    icon: Icons.delete_forever,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
