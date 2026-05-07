import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _userName;
  String? _userEmail;
  String? _userId;
  List<dynamic> _addresses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    try {
      _userId = await AuthService.getUserId();
      _userName = await AuthService.getSavedUserName();
      _userEmail = await AuthService.getSavedEmail();
      
      if (_userId != null) {
        final response = await ApiService.getUserLocation(userId: _userId!);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _addresses = data['addresses'] ?? [];
        }
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// ✏️ Edit Profile Info
  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_userId != null) {
                final response = await ApiService.updateUser(
                  id: _userId!,
                  name: nameController.text,
                  email: emailController.text,
                );
                if (response.statusCode == 200) {
                  await AuthService.saveLoginData(
                    email: emailController.text,
                    loginMethod: 'email',
                    userName: nameController.text,
                    userId: _userId,
                  );
                  _loadUserData();
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  /// 📍 Add New Address
  Future<void> _addNewAddress() async {
    try {
      final position = await LocationService.getCurrentPosition();
      final addressText = await LocationService.getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );
      
      if (_userId != null) {
        final response = await ApiService.saveUserLocation(
          userId: _userId!,
          latitude: position.latitude,
          longitude: position.longitude,
          addressText: addressText,
        );
        if (response.statusCode == 201 || response.statusCode == 200) {
          _loadUserData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Address added successfully!')),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Error adding address: $e');
    }
  }

  /// 🗑️ Delete Address
  Future<void> _deleteAddress(String addressId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final response = await ApiService.deleteAddress(id: addressId);
      if (response.statusCode == 200) {
        _loadUserData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6FAFA),
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Color(0xFF0D5C61),
            fontWeight: FontWeight.w800,
            fontSize: 25,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadUserData,
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _profileHeader(),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Text(
                        'Saved Addresses',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF184F53),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _addNewAddress,
                        icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                        label: const Text('Add New'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_addresses.isEmpty)
                    _buildEmptyState()
                  else
                    ..._addresses.map((addr) => _addressCard(
                          id: addr['_id'] ?? addr['id'],
                          title: 'Location',
                          address: addr['addressText'],
                          isDefault: _addresses.indexOf(addr) == 0,
                        )).toList(),
                  const SizedBox(height: 32),
                  _buildDangerZone(),
                ],
              ),
            ),
      ),
    );
  }

  Widget _profileHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: const Icon(Icons.person, size: 40, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userName ?? 'User Name',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    color: Color(0xFF134A4E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _userEmail ?? 'email@example.com',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _showEditProfileDialog,
                  icon: const Icon(Icons.edit_outlined, size: 14),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressCard({
    required String id,
    required String title,
    required String address,
    bool isDefault = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E8E9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _deleteAddress(id),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.location_off_outlined, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            const Text('No addresses saved yet', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Account Actions',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
        ),
        const SizedBox(height: 12),
        ListTile(
          onTap: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Account'),
                content: const Text('This action is permanent and cannot be undone. Are you sure?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete Permanently'),
                  ),
                ],
              ),
            );
            if (confirm == true && _userId != null) {
              await ApiService.deleteUser(id: _userId!);
              await AuthService.logout();
              if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            }
          },
          leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
          title: const Text('Delete My Account', style: TextStyle(color: Colors.red)),
          tileColor: Colors.red.withOpacity(0.05),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ],
    );
  }
}
