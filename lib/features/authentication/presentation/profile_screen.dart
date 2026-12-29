
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/widgets/common_widgets.dart';
import '../data/authentication_repository_impl.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Student';
  String _email = '';
  int? _userId;

  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _nameController =
  TextEditingController();

  final AuthenticationRepositoryImpl _authRepository =
  AuthenticationRepositoryImpl();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // LOAD PROFILE
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _name = prefs.getString('userName') ?? 'Student';
      _email = prefs.getString('userEmail') ?? '';
      _userId = prefs.getInt('userId');
      _isLoading = false;
    });
  }

  // EDIT PROFILE
  Future<void> _editProfile() async {
    _nameController.text = _name;

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) return;

    final newName = _nameController.text.trim();

    if (newName.isEmpty) {
      _showMessage('Name cannot be empty.');
      return;
    }

    if (newName.length < 3) {
      _showMessage('Name must contain at least 3 characters.');
      return;
    }

    if (_userId == null) {
      _showMessage(
        'User information not found. Please login again.',
      );
      return;
    }

    if (newName == _name) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedRows = await _authRepository.updateUserName(
        _userId!,
        newName,
      );

      if (updatedRows > 0) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userName', newName);

        if (!mounted) return;

        setState(() {
          _name = newName;
        });

        _showMessage('Profile updated successfully!');
      } else {
        _showMessage('Unable to update profile.');
      }
    } catch (e) {
      _showMessage('Something went wrong: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // CHANGE PASSWORD
  Future<void> _changePassword() async {
    if (_userId == null) {
      _showMessage(
        'User information not found. Please login again.',
      );
      return;
    }

    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    bool hideCurrent = true;
    bool hideNew = true;
    bool hideConfirm = true;

    try {
      final shouldChange = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, dialogSetState) {
              return AlertDialog(
                title: const Text('Change Password'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // CURRENT PASSWORD
                      TextField(
                        controller: currentController,
                        obscureText: hideCurrent,
                        decoration: InputDecoration(
                          labelText: 'Current Password',
                          prefixIcon:
                          const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hideCurrent
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              dialogSetState(() {
                                hideCurrent = !hideCurrent;
                              });
                            },
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // NEW PASSWORD
                      TextField(
                        controller: newController,
                        obscureText: hideNew,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          prefixIcon:
                          const Icon(Icons.lock_reset),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hideNew
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              dialogSetState(() {
                                hideNew = !hideNew;
                              });
                            },
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // CONFIRM PASSWORD
                      TextField(
                        controller: confirmController,
                        obscureText: hideConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hideConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              dialogSetState(() {
                                hideConfirm = !hideConfirm;
                              });
                            },
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final current =
                      currentController.text.trim();
                      final newPassword =
                      newController.text.trim();
                      final confirm =
                      confirmController.text.trim();

                      if (current.isEmpty ||
                          newPassword.isEmpty ||
                          confirm.isEmpty) {
                        _showMessage(
                          'Please fill all password fields.',
                        );
                        return;
                      }

                      if (newPassword.length < 6) {
                        _showMessage(
                          'New password must contain at least 6 characters.',
                        );
                        return;
                      }

                      if (newPassword != confirm) {
                        _showMessage(
                          'New password and confirmation do not match.',
                        );
                        return;
                      }

                      if (current == newPassword) {
                        _showMessage(
                          'New password must be different from current password.',
                        );
                        return;
                      }

                      Navigator.pop(dialogContext, true);
                    },
                    child: const Text('Update Password'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (shouldChange != true) return;

      if (!mounted) return;

      setState(() {
        _isSaving = true;
      });

      final success =
      await _authRepository.changeUserPassword(
        _userId!,
        currentController.text.trim(),
        newController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        _showMessage('Password changed successfully!');
      } else {
        _showMessage('Current password is incorrect.');
      }
    } catch (e) {
      _showMessage('Something went wrong: $e');
    } finally {
      currentController.dispose();
      newController.dispose();
      confirmController.dispose();

      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // LOGOUT
  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('isLoggedIn');
    await prefs.remove('userId');
    await prefs.remove('userName');
    await prefs.remove('userEmail');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // SHOW MESSAGE
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ACCOUNT INFORMATION CARD
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        subtitle: Text(
          value.isEmpty ? 'Not available' : value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const AppLoadingIndicator(
        message: 'Loading profile...',
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // PROFILE AVATAR
            CircleAvatar(
              radius: 55,
              backgroundColor:
              primaryColor.withValues(alpha: 0.1),
              child: Icon(
                Icons.person_rounded,
                size: 65,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 15),

            // USER NAME
            Text(
              _name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Student Account',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // EDIT PROFILE BUTTON
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                _isSaving ? null : _editProfile,
                icon: _isSaving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.edit_outlined),
                label: const Text('Edit Profile'),
              ),
            ),

            const SizedBox(height: 12),

            // CHANGE PASSWORD BUTTON
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                _isSaving ? null : _changePassword,
                icon: const Icon(Icons.lock_reset),
                label: const Text('Change Password'),
              ),
            ),

            const SizedBox(height: 30),

            const AppSectionHeading(
              title: 'Account Information',
            ),

            const SizedBox(height: 12),

            // ACCOUNT DETAILS
            _buildInfoCard(
              icon: Icons.person_outline,
              title: 'Full Name',
              value: _name,
              color: primaryColor,
            ),

            _buildInfoCard(
              icon: Icons.email_outlined,
              title: 'Email Address',
              value: _email,
              color: Colors.orange,
            ),

            _buildInfoCard(
              icon: Icons.badge_outlined,
              title: 'User ID',
              value: _userId?.toString() ?? '',
              color: Colors.green,
            ),

            const SizedBox(height: 30),

            // LOGOUT BUTTON
            AppButton(
              text: 'Logout',
              icon: Icons.logout,
              onPressed: _logout,
              isExpanded: true,
            ),
          ],
        ),
      ),
    );
  }
}
