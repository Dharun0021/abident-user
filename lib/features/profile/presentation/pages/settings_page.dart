import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsReminders = false;
  bool _darkMode = false;
  bool _biometricAuth = true;
  String _selectedLanguage = 'English';
  String _selectedTheme = 'Light';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Settings
            _buildSectionHeader('Account Settings'),
            _buildSettingsTile(
              icon: Icons.account_circle_outlined,
              title: 'Account Information',
              subtitle: 'Update your profile details',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.lock_outlined,
              title: 'Change Password',
              subtitle: 'Update your login password',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.verified_user,
              title: 'Two-Factor Authentication',
              subtitle: 'Enhance your account security',
              onTap: () {},
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Notification Settings
            _buildSectionHeader('Notifications'),
            _buildToggleTile(
              icon: Icons.notifications_active_outlined,
              title: 'Push Notifications',
              subtitle: 'Appointment reminders and updates',
              value: _pushNotifications,
              onChanged: (value) {
                setState(() {
                  _pushNotifications = value;
                });
              },
            ),
            _buildToggleTile(
              icon: Icons.email_outlined,
              title: 'Email Notifications',
              subtitle: 'Receive updates via email',
              value: _emailNotifications,
              onChanged: (value) {
                setState(() {
                  _emailNotifications = value;
                });
              },
            ),
            _buildToggleTile(
              icon: Icons.sms_outlined,
              title: 'SMS Reminders',
              subtitle: 'Appointment reminders via SMS',
              value: _smsReminders,
              onChanged: (value) {
                setState(() {
                  _smsReminders = value;
                });
              },
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Display Settings
            _buildSectionHeader('Display & Appearance'),
            _buildDropdownTile(
              icon: Icons.language_outlined,
              title: 'Language',
              subtitle: _selectedLanguage,
              options: ['English', 'Spanish', 'French', 'German', 'Chinese'],
              onSelected: (value) {
                setState(() {
                  _selectedLanguage = value;
                });
              },
            ),
            _buildDropdownTile(
              icon: Icons.palette_outlined,
              title: 'Theme',
              subtitle: _selectedTheme,
              options: ['Light', 'Dark', 'System'],
              onSelected: (value) {
                setState(() {
                  _selectedTheme = value;
                });
              },
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Security Settings
            _buildSectionHeader('Security & Privacy'),
            _buildToggleTile(
              icon: Icons.fingerprint_outlined,
              title: 'Biometric Authentication',
              subtitle: 'Use fingerprint or face recognition',
              value: _biometricAuth,
              onChanged: (value) {
                setState(() {
                  _biometricAuth = value;
                });
              },
            ),
            _buildSettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'View our privacy practices',
              onTap: () {
                Navigator.pushNamed(context, '/privacy-policy');
              },
            ),
            _buildSettingsTile(
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              subtitle: 'Review our terms of service',
              onTap: () {
                Navigator.pushNamed(context, '/terms-conditions');
              },
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Support & Feedback
            _buildSectionHeader('Support & Feedback'),
            _buildSettingsTile(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Get help with common issues',
              onTap: () {
                Navigator.pushNamed(context, '/help-support');
              },
            ),
            _buildSettingsTile(
              icon: Icons.feedback_outlined,
              title: 'Send Feedback',
              subtitle: 'Share your suggestions and feedback',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.bug_report_outlined,
              title: 'Report an Issue',
              subtitle: 'Report bugs or technical problems',
              onTap: () {},
            ),
            _buildSettingsTile(
              icon: Icons.info_outline,
              title: 'About ABIDANT',
              subtitle: 'Version 1.0.0 • Build 2026.1',
              onTap: () {},
            ),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Danger Zone
            _buildSectionHeader('Danger Zone'),
            _buildSettingsTile(
              icon: Icons.backup_outlined,
              title: 'Download My Data',
              subtitle: 'Export your personal health records',
              onTap: () {
                _showConfirmationDialog(
                  'Download Data',
                  'Your data will be downloaded as a secure file. Continue?',
                );
              },
              tileColor: Colors.orange.withValues(alpha: 0.05),
              iconColor: Colors.orange,
            ),
            _buildSettingsTile(
              icon: Icons.logout_outlined,
              title: 'Logout',
              subtitle: 'Sign out from this device',
              onTap: () {
                _showConfirmationDialog(
                  'Logout',
                  'Are you sure you want to logout?',
                );
              },
              tileColor: Colors.red.withValues(alpha: 0.05),
              iconColor: Colors.red,
            ),
            _buildSettingsTile(
              icon: Icons.delete_forever_outlined,
              title: 'Delete Account',
              subtitle: 'Permanently delete your account',
              onTap: () {
                _showConfirmationDialog(
                  'Delete Account',
                  'This action cannot be undone. All your data will be permanently deleted. Continue?',
                  isDestructive: true,
                );
              },
              tileColor: Colors.red.withValues(alpha: 0.05),
              iconColor: Colors.red,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? tileColor,
    Color? iconColor,
  }) {
    return Container(
      color: tileColor,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          icon,
          color: iconColor ?? AppColors.primary,
          size: 24,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Icon(icon, color: AppColors.primary, size: 24),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.grey,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<String> options,
    required Function(String) onSelected,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Icon(icon, color: AppColors.primary, size: 24),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: Colors.grey,
        ),
      ),
      trailing: PopupMenuButton<String>(
        onSelected: onSelected,
        itemBuilder: (BuildContext context) {
          return options.map((String option) {
            return PopupMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList();
        },
        child: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }

  void _showConfirmationDialog(
    String title,
    String message, {
    bool isDestructive = false,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title confirmed'),
                  backgroundColor: isDestructive ? Colors.red : AppColors.primary,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive ? Colors.red : AppColors.primary,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
