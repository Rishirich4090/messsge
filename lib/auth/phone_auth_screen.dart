import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:messsge/providers/auth_provider.dart';
import 'package:messsge/core/utils/validators.dart';
import 'package:messsge/widgets/custom_button.dart';
import 'package:messsge/widgets/custom_text_field.dart';
import 'package:messsge/auth/profile_setup_screen.dart';
import 'package:messsge/screens/chat_list/chat_list_screen.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    await authProvider.sendOtp(_phoneController.text.trim());

    if (authProvider.error == null) {
      if (mounted) {
        setState(() {
          _otpSent = true;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('OTP sent to your phone')));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(authProvider.error!)));
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter OTP code')));
      return;
    }

    final authProvider = context.read<AuthProvider>();

    // Check if verification ID exists
    if (authProvider.lastVerificationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification ID not found. Please request OTP again.'),
        ),
      );
      return;
    }

    final isNewUser = await authProvider.verifyOtp(
      _otpController.text.trim(),
      authProvider.lastVerificationId!,
    );

    if (authProvider.error == null) {
      if (mounted) {
        if (isNewUser) {
          // Navigate to profile setup for new users
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const ProfileSetupScreen()),
          );
        } else {
          // Navigate to chat list for existing users
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const ChatListScreen()),
          );
        }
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // App Logo/Title
                Text(
                  'Messsge',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _otpSent
                      ? 'Enter verification code'
                      : 'Sign in with phone number',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                if (!_otpSent) ...[
                  // Phone Number Input
                  CustomTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    hint: '+1234567890',
                    keyboardType: TextInputType.phone,
                    prefixIcon: const Icon(Icons.phone),
                    validator: Validators.validatePhone,
                  ),
                  const SizedBox(height: 24),

                  // Send OTP Button
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      return CustomButton(
                        text: 'Send OTP',
                        onPressed: _sendOtp,
                        isLoading: authProvider.isLoading,
                        icon: Icons.send,
                      );
                    },
                  ),
                ] else ...[
                  // OTP Input
                  CustomTextField(
                    controller: _otpController,
                    label: 'OTP Code',
                    hint: '123456',
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.lock),
                    maxLength: 6,
                    validator: Validators.validateOtp,
                  ),
                  const SizedBox(height: 16),

                  // Resend OTP
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _otpSent = false;
                        _otpController.clear();
                      });
                    },
                    child: const Text('Change phone number'),
                  ),
                  const SizedBox(height: 8),

                  // Verify OTP Button
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      return CustomButton(
                        text: 'Verify & Continue',
                        onPressed: _verifyOtp,
                        isLoading: authProvider.isLoading,
                        icon: Icons.check,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
