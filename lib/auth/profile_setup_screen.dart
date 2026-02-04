import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:messsge/providers/auth_provider.dart';
import 'package:messsge/models/user_model.dart';
import 'package:messsge/core/utils/validators.dart';
import 'package:messsge/core/constants/constants.dart';
import 'package:messsge/widgets/custom_button.dart';
import 'package:messsge/widgets/custom_text_field.dart';
import 'package:messsge/screens/chat_list/chat_list_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String _selectedGender = AppConstants.genderOptions[0];
  DateTime _selectedDob = DateTime.now().subtract(
    const Duration(days: 365 * 20),
  );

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
        // Auto-calculate age
        final age = DateTime.now().year - picked.year;
        _ageController.text = age.toString();
      });
    }
  }

  Future<void> _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUserId;
    final phone = authProvider.firebaseUser?.phoneNumber;

    if (userId == null || phone == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Authentication error. Please try again.'),
        ),
      );
      return;
    }

    final user = UserModel(
      userId: userId,
      phone: phone,
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _selectedGender,
      dob: _selectedDob,
      createdAt: DateTime.now(),
    );

    await authProvider.createUserProfile(user);

    if (authProvider.error == null) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const ChatListScreen()),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(authProvider.error!)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tell us about yourself',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Name
                CustomTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'John Doe',
                  prefixIcon: const Icon(Icons.person),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),

                // Age
                CustomTextField(
                  controller: _ageController,
                  label: 'Age',
                  hint: '25',
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.cake),
                  validator: Validators.validateAge,
                ),
                const SizedBox(height: 16),

                // Gender Dropdown
                DropdownButtonFormField<String>(
                  value: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc),
                  ),
                  items: AppConstants.genderOptions.map((gender) {
                    return DropdownMenuItem(value: gender, child: Text(gender));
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

                // Date of Birth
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
                const SizedBox(height: 32),

                // Complete Profile Button
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return CustomButton(
                      text: 'Complete Profile',
                      onPressed: _completeProfile,
                      isLoading: authProvider.isLoading,
                      icon: Icons.check_circle,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
