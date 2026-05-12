import 'dart:async';

import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:abident_application/core/services/auth_service.dart';
import 'package:abident_application/core/services/api_service.dart';
import '../../../products/presentation/pages/products_page.dart';
import '../../../services/presentation/pages/service_detail_page.dart';
import '../../../booking/presentation/pages/booking_page.dart';
import '../../../booking/presentation/pages/appointment_history_page.dart';
import '../../../services/data/sample_services.dart';
import '../../../auth/presentation/pages/onboarding_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../profile/presentation/pages/help_support_page.dart';
import '../../../profile/presentation/pages/settings_page.dart';
import '../../../profile/presentation/pages/privacy_policy_page.dart';
import '../../../profile/presentation/pages/terms_and_conditions_page.dart';
import 'package:abident_application/features/notifications/presentation/pages/notifications_page.dart';
import '../../../../core/services/notification_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _ClinicFact extends StatelessWidget {
  final IconData icon;
  final String topText;
  final String bottomText;

  const _ClinicFact({
    required this.icon,
    required this.topText,
    required this.bottomText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                topText,
                style: AppTextStyles.label,
              ),
              const SizedBox(height: 1),
              Text(
                bottomText,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReturningBenefit extends StatelessWidget {
  const _ReturningBenefit({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF6F5),
            borderRadius: BorderRadius.circular(21),
          ),
          child: Icon(icon, size: 22, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _HomePageState extends State<HomePage> {
  static const int _homeCardCount = 3;
  int _currentIndex = 0;
  int _homeCardIndex = 0;
  String? _userEmail;
  String? _selectedDoctorId; // Store the first doctor ID
  String? _selectedDoctorName = 'Select a Doctor';
  List<dynamic> _doctors = [];
  String? _bookingInitialVisitType;
  late PageController _homeCardController;
  Timer? _homeCardAutoSlideTimer;
  bool _isHoldingHomeCard = false;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
    _fetchDoctors();
    _loadSavedDoctor();
    _homeCardController = PageController(viewportFraction: 0.92);
    _startHomeCardAutoSlide();
  }

  Future<void> _loadSavedDoctor() async {
    final doctorId = await AuthService.getSelectedDoctorId();
    final doctorName = await AuthService.getSelectedDoctorName();
    if (mounted) {
      setState(() {
        _selectedDoctorId = doctorId;
        _selectedDoctorName = doctorName ?? 'Select a Doctor';
      });
    }
  }

  Future<void> _fetchDoctors() async {
    try {
      final response = await ApiService.getAllDoctors();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final doctors = data['doctors'] as List?;
        if (doctors != null && doctors.isNotEmpty) {
          if (mounted) {
            setState(() {
              _doctors = doctors;
              // Only auto-set first doctor if none is selected
              if (_selectedDoctorId == null) {
                _selectedDoctorId = doctors[0]['_id'];
                _selectedDoctorName = doctors[0]['name'] ?? 'Unknown';
              }
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching doctors: $e');
    }
  }

  @override
  void dispose() {
    _homeCardAutoSlideTimer?.cancel();
    _homeCardController.dispose();
    super.dispose();
  }

  void _startHomeCardAutoSlide() {
    _homeCardAutoSlideTimer?.cancel();
    _homeCardAutoSlideTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_homeCardController.hasClients || _isHoldingHomeCard) return;

      final nextPage = (_homeCardIndex + 1) % _homeCardCount;
      _homeCardController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  Future<void> _loadUserEmail() async {
    final email = await AuthService.getSavedEmail();
    setState(() {
      _userEmail = email;
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingPage()),
        (route) => false,
      );
    }
  }

  // ignore: unused_element
  void _showTermsAndConditions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms and Conditions'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                '1. Use License',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Permission is granted to temporarily download one copy of the materials (information or software) on Abidant\'s website for personal, non-commercial transitory viewing only.',
              ),
              SizedBox(height: 16),
              Text(
                '2. Disclaimer',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'The materials on Abidant\'s website are provided on an \'as is\' basis. Abidant makes no warranties, expressed or implied, and hereby disclaims and negates all other warranties including, without limitation, implied warranties or conditions of merchantability, fitness for a particular purpose.',
              ),
              SizedBox(height: 16),
              Text(
                '3. Limitations',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'In no event shall Abidant or its suppliers be liable for any damages (including, without limitation, damages for loss of data or profit, or due to business interruption) arising out of the use or inability to use the materials on Abidant\'s website.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openDrawerPage(Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: isSelected ? const Color(0xFFEFF5F5) : null,
        leading: Icon(icon, color: const Color(0xFF184F53), size: 20),
        title: Text(
          title,
          style: TextStyle(
            color: const Color(0xFF143F43),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  void _showDoctorSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select a Doctor'),
        content: SingleChildScrollView(
          child: _doctors.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _doctors.map((doctor) {
                    final isSelected = _selectedDoctorId == doctor['_id'];
                    return GestureDetector(
                      onTap: () async {
                        // Save doctor selection
                        await AuthService.saveDoctorSelection(
                          doctorId: doctor['_id'],
                          doctorName: doctor['name'] ?? 'Unknown',
                          doctorSpecialization: doctor['specialization'] ?? 'Dentist',
                        );

                        if (mounted) {
                          setState(() {
                            _selectedDoctorId = doctor['_id'];
                            _selectedDoctorName = doctor['name'] ?? 'Unknown';
                          });
                          Navigator.pop(context);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    doctor['name'] ?? 'Unknown',
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              doctor['specialization'] ?? 'Dentist',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 8),
                const Text(
                  'ABIDANT',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Good Morning, ${_userEmail?.split('@')[0] ?? 'Patient'}',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        toolbarHeight: 70,
        actions: [
          ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: NotificationService.notificationsNotifier,
            builder: (context, notifications, _) {
              final unreadCount = notifications.where((n) => n['isRead'] == false).length;
              
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: AppColors.primary),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationsPage()),
                      );
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: AppColors.primary),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(18)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D666D), Color(0xFF0F848A)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.4),
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _userEmail?.split('@')[0] ?? 'Patient',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16 / 1.1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _userEmail ?? 'user@example.com',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Dr. $_selectedDoctorName',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                  children: [
                    _drawerItem(
                      icon: Icons.person_outline_rounded,
                      title: 'My Profile',
                      onTap: () => _openDrawerPage(const ProfilePage()),
                    ),
                    _drawerItem(
                      icon: Icons.calendar_today_outlined,
                      title: 'Appointments',
                      isSelected: true,
                      onTap: () => _openDrawerPage(AppointmentHistoryPage(
                        onBookNewAppointment: () {
                          Navigator.pop(context);
                          setState(() {
                            _currentIndex = 1;
                            _bookingInitialVisitType = null;
                          });
                        },
                      )),
                    ),
                    _drawerItem(
                      icon: Icons.person_add_outlined,
                      title: 'Select Doctor',
                      onTap: () {
                        Navigator.pop(context);
                        _showDoctorSelectionDialog();
                      },
                    ),
                    _drawerItem(
                      icon: Icons.emergency_outlined,
                      title: 'Emergency Care',
                      onTap: () => Navigator.pop(context),
                    ),
                    _drawerItem(
                      icon: Icons.support_agent_outlined,
                      title: 'Help & Support',
                      onTap: () => _openDrawerPage(const HelpSupportPage()),
                    ),
                    _drawerItem(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      onTap: () => _openDrawerPage(const SettingsPage()),
                    ),
                    _drawerItem(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      onTap: () => _openDrawerPage(const PrivacyPolicyPage()),
                    ),
                    _drawerItem(
                      icon: Icons.description_outlined,
                      title: 'Terms & Conditions',
                      onTap: () => _openDrawerPage(const TermsAndConditionsPage()),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        _logout();
                      },
                      icon: const Icon(Icons.logout_rounded, color: Colors.red),
                      label: const Text(
                        'Logout',
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE6E6E6)),
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 98,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDDF0F0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Dental Care\nat Your Doorstep',
                                  style: TextStyle(
                                    color: Color(0xFF0F4D50),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16 / 1.2,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'We come to you with\ncomplete equipment.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF4E686A),
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 4,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/images/on3.png',
                                height: 78,
                                fit: BoxFit.cover,
                                alignment: Alignment.center,
                                filterQuality: FilterQuality.low,
                                cacheWidth: 220,
                                errorBuilder: (_, __, ___) => Container(
                                  height: 78,
                                  color: const Color(0xFFEAF5F5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: _buildBody(_currentIndex),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            // Clear initial visit type when switching tabs manually
            if (index != 1) _bookingInitialVisitType = null;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        showUnselectedLabels: true,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: [
          BottomNavigationBarItem(icon: _navIcon(Icons.home, 0), label: 'Home'),
          BottomNavigationBarItem(
            icon: _navIcon(Icons.calendar_today_outlined, 1),
            label: 'Booking',
          ),
          BottomNavigationBarItem(
            icon: _navIcon(Icons.person_add_outlined, 2),
            label: 'Returning',
          ),
          BottomNavigationBarItem(
            icon: _navIcon(Icons.shopping_bag_outlined, 3),
            label: 'Product',
          ),
        ],
      ),
    );
  }

  Widget _navIcon(IconData iconData, int index) {
    if (_currentIndex == index) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFB2EBF2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(iconData, color: AppColors.primary),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Icon(iconData),
    );
  }

  Widget _buildBody(int currentIndex) {
    switch (currentIndex) {
      case 0:
        // Home page
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 210,
                child: Listener(
                  onPointerDown: (_) => setState(() => _isHoldingHomeCard = true),
                  onPointerUp: (_) => setState(() => _isHoldingHomeCard = false),
                  onPointerCancel: (_) => setState(() => _isHoldingHomeCard = false),
                  child: PageView(
                    controller: _homeCardController,
                    onPageChanged: (index) {
                      setState(() => _homeCardIndex = index);
                    },
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildTopHomeCard(
                        chipText: 'DENTAL CHECKUP',
                        title: 'Book Your Dental\nCheckup Today',
                        subtitle:
                            'Early care prevents major problems. Get expert consultation instantly.',
                        colors: const [Color(0xFF0B7A80), Color(0xFF2F959A)],
                        onTap: () => setState(() => _currentIndex = 1),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _buildTopHomeCard(
                        chipText: 'APP BENEFITS',
                        title: 'Offer for\nApp Booking Customers',
                        subtitle:
                            'Get priority slots and exclusive in-app treatment offers when you book now.',
                        colors: const [Color(0xFF136F75), Color(0xFF3F8E92)],
                        onTap: () => setState(() => _currentIndex = 1),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: _buildTopHomeCard(
                        chipText: 'HOME VISIT',
                        title: 'Dental Care\nat Your Doorstep',
                        subtitle:
                            'We go to you, so you can stay comfortable at home.',
                        colors: const [Color(0xFF0E7C82), Color(0xFF7CB6BB)],
                        onTap: () {
                          setState(() {
                            _bookingInitialVisitType = 'Home Visit';
                            _currentIndex = 1;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _homeCardCount,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: _homeCardIndex == index ? 16 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: _homeCardIndex == index
                          ? AppColors.primary
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildHomeVisitWidget(),
              const SizedBox(height: 12),
              _buildAboutClinicCard(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Our Services',
                    style: AppTextStyles.headingMedium,
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _currentIndex = 2),
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    children: [
                      Expanded(
                        child: _buildCompactServiceTile(
                          imageAsset: 'assets/images/alignerog.png',
                          imageScale: 1.1,
                          title: 'Aligners',
                          onTap: () {
                            final service = sampleServices.firstWhere(
                              (s) => s.id == '1',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ServiceDetailPage(service: service),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCompactServiceTile(
                          imageAsset: 'assets/images/crwonog.png',
                          imageScale: 1.9,
                          title: 'Crowns',
                          onTap: () {
                            final service = sampleServices.firstWhere(
                              (s) => s.id == '2',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ServiceDetailPage(service: service),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCompactServiceTile(
                          imageAsset: 'assets/images/bracesog.png',
                          imageScale: 1.3,
                          title: 'Braces',
                          onTap: () {
                            final service = sampleServices.firstWhere(
                              (s) => s.id == '3',
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ServiceDetailPage(service: service),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCompactServiceTile(
                          imageAsset: 'assets/images/dental.png',
                          title: 'Dental Care',
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Why Choose Abidant?',
                style: AppTextStyles.headingLarge,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildWhyChooseItem(
                      icon: Icons.calendar_month_outlined,
                      title: 'Advanced\nEquipment',
                    ),
                  ),
                  _buildSectionDivider(),
                  Expanded(
                    child: _buildWhyChooseItem(
                      icon: Icons.person_outline,
                      title: 'Experienced\nDentist',
                    ),
                  ),
                  _buildSectionDivider(),
                  Expanded(
                    child: _buildWhyChooseItem(
                      icon: Icons.health_and_safety_outlined,
                      title: 'Hygienic\nEnvironment',
                    ),
                  ),
                  _buildSectionDivider(),
                  Expanded(
                    child: _buildWhyChooseItem(
                      icon: Icons.favorite_border,
                      title: 'Personalized\nCare',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _buildReviewsCard(),
              const SizedBox(height: 14),
              _buildBookingWidget(),
            ],
          ),
        );
      case 1:
        // Booking page
        return BookingPage(
          doctorId: _selectedDoctorId,
          initialVisitType: _bookingInitialVisitType,
        );
      case 2:
        // Returning Patients page
        return _buildReturningPatientsPage();
      case 3:
        // Products page
        return ProductsPage();
      default:
        return const Center(child: Text('Home'));
    }
  }

  Widget _buildTopHomeCard({
    required String chipText,
    required String title,
    required String subtitle,
    required List<Color> colors,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
            ),
            child: Text(
              chipText,
              style: const TextStyle(
                fontSize: 9,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.35,
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: () => setState(() => _currentIndex = 1),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0B7A80),
                elevation: 0,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Book Now',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildAboutClinicCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAboutClinicContent(),
                    const SizedBox(height: 14),
                    _buildAboutClinicImage(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _buildAboutClinicContent(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 4,
                      child: _buildAboutClinicImage(),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildAboutClinicContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('About Our Clinic', style: AppTextStyles.title),
        const SizedBox(height: 6),
        const Text(
          'ABIDANT',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Expert dental care with a patient-first approach.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            Expanded(
              child: _ClinicFact(
                icon: Icons.workspace_premium_outlined,
                topText: '10+',
                bottomText: 'Years',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _ClinicFact(
                icon: Icons.medical_services_outlined,
                topText: 'Modern',
                bottomText: 'Equipment',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutClinicImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: 1,
        child: Image.asset(
          'assets/images/chair.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.background,
            alignment: Alignment.center,
            child: const Icon(
              Icons.local_hospital,
              color: AppColors.primary,
              size: 36,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactServiceTile({
    IconData? icon,
    required String title,
    String? imageAsset,
    double imageWidth = 34,
    double imageHeight = 34,
    double imageScale = 1.0,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 98,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageAsset != null)
              SizedBox(
                width: imageWidth,
                height: imageHeight,
                child: ClipRect(
                  child: Transform.scale(
                    scale: imageScale,
                    child: Image.asset(
                      imageAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              )
            else
              Icon(
                icon ?? Icons.medical_services_outlined,
                size: 24,
                color: AppColors.primary,
              ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeVisitWidget() {
    return GestureDetector(
      onTap: () => setState(() {
        _bookingInitialVisitType = 'Home Visit';
        _currentIndex = 1;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F6F7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE4EAEB)),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/on5.png',
              width: 74,
              height: 52,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.directions_car_filled_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Home Visit Available',
                    style: TextStyle(
                      fontSize: 32 / 2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF13484B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Our dentist will visit your location with all necessary equipment.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF1B4C4F),
              size: 32,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionDivider() {
    return Container(
      width: 1,
      height: 62,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(horizontal: 2),
    );
  }

  Widget _buildWhyChooseItem({required IconData icon, required String title}) {
    return Column(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.background,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B7F82), Color(0xFF2E8D90)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/teethbk.png',
            width: 64,
            height: 64,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.health_and_safety_outlined,
              color: Colors.white.withValues(alpha: 0.3),
              size: 32,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Free Dental Checkup\nFor First Visit',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                height: 1.15,
                letterSpacing: 0.2,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => setState(() => _currentIndex = 1),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimary,
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Book Now', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildReviewMetric(
              value: '4.8',
              subtitle: 'Rating',
              trailing: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, size: 10, color: Colors.amber),
                  Icon(Icons.star, size: 10, color: Colors.amber),
                  Icon(Icons.star, size: 10, color: Colors.amber),
                  Icon(Icons.star, size: 10, color: Colors.amber),
                  Icon(Icons.star, size: 10, color: Colors.amber),
                ],
              ),
            ),
          ),
          _buildSectionDivider(),
          Expanded(
            child: _buildReviewMetric(value: '15K+', subtitle: 'Happy Patients'),
          ),
          _buildSectionDivider(),
          Expanded(
            child: _buildReviewMetric(
              valueIcon: Icons.verified_user_outlined,
              subtitle: 'Certified\nClinic',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewMetric({
    String? value,
    IconData? valueIcon,
    required String subtitle,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (valueIcon != null)
            Icon(valueIcon, size: 24, color: AppColors.primary)
          else
            Text(
              value ?? '',
              style: const TextStyle(
                fontSize: 32 / 2,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          if (trailing != null) ...[
            const SizedBox(height: 2),
            trailing,
          ],
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturningPatientsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A7B80), Color(0xFF116E73)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        child: const Text(
                          'RETURNING PATIENT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Welcome Back!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 38 / 2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Priority care. Faster access.\nWe\'re here for your healthy smile.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.35,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Image.asset(
                  'assets/images/returingp.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6F5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD7EFED),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PRIORITY ACCESS',
                        style: TextStyle(
                          color: Color(0xFF0B5F63),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Expanded(
                            child: _ReturningMiniItem(
                              icon: Icons.schedule_rounded,
                              text: 'Same-day\nAppointments',
                            ),
                          ),
                          Expanded(
                            child: _ReturningMiniItem(
                              icon: Icons.bolt_rounded,
                              text: 'Priority\nTreatment',
                            ),
                          ),
                          Expanded(
                            child: _ReturningMiniItem(
                              icon: Icons.verified_user_outlined,
                              text: 'All Treatments\nAvailable',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => setState(() => _currentIndex = 1),
                          icon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                          ),
                          label: const Text('Book Appointment'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0B7A80),
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionTitle('RECENT ACTIVITY'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F6F5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.medical_services_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last Visit',
                        style: TextStyle(
                          color: Color(0xFF466162),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Teeth Cleaning',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Dr. Aravind Kumar',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F6F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Completed',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => setState(() => _currentIndex = 1),
                      child: const Text('Book Again'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionTitle('BENEFITS FOR YOU'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: _ReturningBenefit(
                    icon: Icons.verified_user_outlined,
                    title: 'Priority\nScheduling',
                  ),
                ),
                Expanded(
                  child: _ReturningBenefit(
                    icon: Icons.schedule_rounded,
                    title: 'Faster\nTreatment',
                  ),
                ),
                Expanded(
                  child: _ReturningBenefit(
                    icon: Icons.local_offer_outlined,
                    title: 'Exclusive\nOffers',
                  ),
                ),
                Expanded(
                  child: _ReturningBenefit(
                    icon: Icons.person_outline_rounded,
                    title: 'Personalized\nCare',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionTitle('DENTAL CARE PRODUCTS'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6F5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE4EEEE)),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/productbanner.png',
                    width: 90,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 90,
                      height: 72,
                      color: Colors.white,
                      child: const Icon(Icons.shopping_bag_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dental Care Products',
                        style: TextStyle(
                          color: Color(0xFF0E5F62),
                          fontWeight: FontWeight.w700,
                          fontSize: 18 / 2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Care for your smile everyday with recommended products.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: () => setState(() => _currentIndex = 3),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('View Products'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => setState(() => _currentIndex = 1),
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: const Text('Book Your Appointment'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22 / 2,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1C4E50),
        letterSpacing: 0.3,
      ),
    );
  }

}

class _ReturningMiniItem extends StatelessWidget {
  const _ReturningMiniItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 12, color: const Color(0xFF0B5F63)),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 9,
              height: 1.2,
              color: Color(0xFF2C5A5D),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
