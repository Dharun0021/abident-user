import 'package:flutter/material.dart';
import 'dart:convert';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/api_service.dart';
import 'package:google_fonts/google_fonts.dart';

class AppointmentHistoryPage extends StatefulWidget {
  final VoidCallback? onBookNewAppointment;
  const AppointmentHistoryPage({super.key, this.onBookNewAppointment});

  @override
  State<AppointmentHistoryPage> createState() => _AppointmentHistoryPageState();
}

class _AppointmentHistoryPageState extends State<AppointmentHistoryPage> {
  int _tabIndex = 0;
  bool _isLoading = true;
  List<dynamic> _allBookings = [];
  List<dynamic> _filteredBookings = [];

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getUserBookings();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _allBookings = data['bookings'] ?? [];
          _applyFilter();
        });
      }
    } catch (e) {
      debugPrint('Error fetching bookings: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    setState(() {
      if (_tabIndex == 0) {
        // Upcoming: PENDING, ACCEPTED, RESCHEDULED
        _filteredBookings = _allBookings.where((b) {
          final s = b['status'];
          return s == 'PENDING' || s == 'ACCEPTED' || s == 'RESCHEDULED';
        }).toList();
      } else if (_tabIndex == 1) {
        // Completed: For now, we don't have a 'COMPLETED' status, 
        // so we could show old ACCEPTED ones or just empty
        _filteredBookings = []; 
      } else {
        // Cancelled: REJECTED
        _filteredBookings = _allBookings.where((b) => b['status'] == 'REJECTED').toList();
      }
    });
  }

  String _getMonthName(int month) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return months[month - 1];
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'ACCEPTED': return const Color(0xFF3DAA5C);
      case 'PENDING': return const Color(0xFFF39A3D);
      case 'REJECTED': return const Color(0xFFE53935);
      case 'RESCHEDULED': return Colors.blue;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAFA),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 24, height: 24),
            const SizedBox(width: 8),
            const Text(
              'ABIDANT',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 20 / 1.2,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Appointments',
                style: TextStyle(
                  fontSize: 30 / 1.2,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D5C61),
                ),
              ),
              const SizedBox(height: 12),
              _tabBar(),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : _filteredBookings.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _fetchBookings,
                            color: AppColors.primary,
                            child: ListView.builder(
                              itemCount: _filteredBookings.length,
                              itemBuilder: (context, index) {
                                final booking = _filteredBookings[index];
                                final treatment = booking['treatment'];
                                final doctor = booking['doctorId'];
                                final date = DateTime.parse(treatment['date']);
                                final location = booking['location']?['addressText'] ?? 'No location provided';

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _appointmentCard(
                                    day: date.day.toString().padLeft(2, '0'),
                                    month: _getMonthName(date.month),
                                    time: treatment['time'],
                                    status: booking['status'],
                                    statusColor: _getStatusColor(booking['status']),
                                    title: treatment['type'],
                                    doctor: doctor != null ? 'Dr. ${doctor['name']}' : 'Doctor not assigned',
                                    location: location,
                                  ),
                                );
                              },
                            ),
                          ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.onBookNewAppointment ?? () {},
                  icon: const Icon(Icons.calendar_month_rounded, size: 18),
                  label: const Text('Book New Appointment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabBar() {
    final tabs = ['Upcoming', 'Completed', 'Cancelled'];
    return Row(
      children: List.generate(tabs.length, (index) {
        final selected = _tabIndex == index;
        return Padding(
          padding: EdgeInsets.only(right: index == tabs.length - 1 ? 0 : 8),
          child: GestureDetector(
            onTap: () {
              setState(() => _tabIndex = index);
              _applyFilter();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE1E7E7)),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : const Color(0xFF2F4A4C),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _appointmentCard({
    required String day,
    required String month,
    required String time,
    required String status,
    required Color statusColor,
    required String title,
    required String doctor,
    required String location,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2EAEA)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      month,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      day,
                      style: const TextStyle(
                        fontSize: 22 / 1.2,
                        color: Color(0xFF0D5C61),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          time,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.edit_calendar_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                label: const Text(
                  'Reschedule',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
                label: const Text(
                  'View Details',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No ${_tabIndex == 0 ? "Upcoming" : _tabIndex == 1 ? "Completed" : "Cancelled"} Appointments',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your scheduled appointments will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }
}
