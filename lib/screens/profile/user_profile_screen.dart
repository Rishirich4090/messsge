import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:messsge/providers/user_provider.dart';
import 'package:messsge/providers/auth_provider.dart';
import 'package:messsge/services/user_service.dart';
import 'package:messsge/widgets/user_avatar.dart';
import 'package:messsge/widgets/loading_indicator.dart';
import 'package:messsge/widgets/custom_button.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;

  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final UserService _userService = UserService();

  void _showBlockDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Block User'),
          content: const Text('Are you sure you want to block this user?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final authProvider = context.read<AuthProvider>();
                final userProvider = context.read<UserProvider>();

                if (authProvider.currentUserId != null) {
                  await userProvider.blockUser(
                    authProvider.currentUserId!,
                    widget.userId,
                  );

                  if (mounted) {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User blocked')),
                    );
                  }
                }
              },
              child: const Text('Block', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showReportDialog() {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Report User'),
          content: TextField(
            controller: reasonController,
            decoration: const InputDecoration(
              hintText: 'Reason for reporting...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final reason = reasonController.text.trim();
                if (reason.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a reason')),
                  );
                  return;
                }

                final authProvider = context.read<AuthProvider>();
                final userProvider = context.read<UserProvider>();

                if (authProvider.currentUserId != null) {
                  await userProvider.reportUser(
                    reporterId: authProvider.currentUserId!,
                    reportedUserId: widget.userId,
                    reason: reason,
                  );

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User reported')),
                    );
                  }
                }
              },
              child: const Text('Report'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: FutureBuilder(
        future: _userService.getUserById(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(message: 'Loading profile...');
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('User not found'));
          }

          final user = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Avatar
                UserAvatar(name: user.name, radius: 60),
                const SizedBox(height: 24),

                // Name
                Text(
                  user.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 32),

                // User Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInfoRow(Icons.cake, 'Age', '${user.age} years'),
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
                const SizedBox(height: 32),

                // Block Button
                CustomButton(
                  text: 'Block User',
                  onPressed: _showBlockDialog,
                  isOutlined: true,
                  icon: Icons.block,
                ),
                const SizedBox(height: 16),

                // Report Button
                CustomButton(
                  text: 'Report User',
                  onPressed: _showReportDialog,
                  isOutlined: true,
                  icon: Icons.report,
                ),
              ],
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
