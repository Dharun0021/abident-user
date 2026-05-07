import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:abident_application/core/services/location_service.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart';
import 'package:abident_application/core/services/auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/booking.dart';
import '../../data/sample_treatments.dart';

/// Holds availability data for one date
class _DayAvailability {
  final DateTime date;
  final List<String> slots; // e.g. ["09:00 - 10:00", "10:00 - 11:00"]
  _DayAvailability({required this.date, required this.slots});
}

class BookingPage extends StatefulWidget {
  /// Pass doctorId to load real availability. Leave null to show empty state.
  final String? doctorId;
  /// Optional initial visit type (e.g. 'Home Visit')
  final String? initialVisitType;

  const BookingPage({Key? key, this.doctorId, this.initialVisitType}) : super(key: key);

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final BookingData bookingData = BookingData();
  List<Treatment> treatments = sampleTreatments;
  final TextEditingController _detailsController = TextEditingController();
  bool _isBooking = false;
  bool _isDetectingLocation = false;
  String? _detectedAddress;
  double? _detectedLat;
  double? _detectedLng;
  bool _isLocationFromDB = false;

  // ── Availability ──────────────────────────────────────────────
  bool _isFetchingSlots = false;
  List<_DayAvailability> _availabilityDays = [];
  int _selectedDateIndex = 0;
  List<String> _timeSlotsForSelectedDay = [];

  final List<String> _specificReasons = const [
    'Teeth Cleaning',
    'Tooth Pain',
    'Whitening',
    'Follow-up',
  ];

  String _selectedNeed = 'General Checkup';
  String _selectedReason = 'Teeth Cleaning';
  String _selectedVisitType = 'Clinic Visit';

  @override
  void initState() {
    super.initState();
    if (widget.initialVisitType != null) {
      _selectedVisitType = widget.initialVisitType!;
    }
    final first = treatments.first;
    bookingData.selectedTreatmentId = first.id;
    bookingData.totalPrice = first.price;
    bookingData.selectedDate = DateTime.now();
    _fetchExistingAddress();
    _fetchAvailability();
  }

  // ── Fetch availability from backend ───────────────────────────
  Future<void> _fetchAvailability() async {
    final doctorId = widget.doctorId;
    // If no doctorId passed, use a default (change this to real selection logic later)
    final id = doctorId ?? '';
    if (id.isEmpty) return;

    setState(() => _isFetchingSlots = true);
    try {
      final response = await ApiService.getDoctorAvailability(doctorId: id);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = (data['availabilities'] as List);

        final days = <_DayAvailability>[];
        for (final item in list) {
          final date = DateTime.parse(item['date'] as String);
          final rawSlots = item['slots'] as Map<String, dynamic>? ?? {};

          // Sort slot keys: slot1, slot2 ...
          final keys = rawSlots.keys.toList()..sort();
          final slotStrings = keys.map((k) {
            final s = rawSlots[k] as Map<String, dynamic>;
            return '${s['startTime']} - ${s['endTime']}';
          }).toList();

          if (slotStrings.isNotEmpty) {
            days.add(_DayAvailability(date: date, slots: slotStrings));
          }
        }

        setState(() {
          _availabilityDays = days;
          _selectedDateIndex = 0;
          if (days.isNotEmpty) {
            _timeSlotsForSelectedDay = days[0].slots;
            bookingData.selectedDate = days[0].date;
            bookingData.selectedTime = days[0].slots.isNotEmpty ? days[0].slots[0] : null;
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching availability: $e');
    } finally {
      setState(() => _isFetchingSlots = false);
    }
  }

  Future<void> _fetchExistingAddress() async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return;

      final response = await ApiService.getUserLocation(userId: userId);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final addresses = data['addresses'] as List?;
        if (addresses != null && addresses.isNotEmpty) {
          setState(() {
            _detectedAddress = addresses[0]['addressText'];
            _detectedLat = (addresses[0]['latitude'] as num?)?.toDouble();
            _detectedLng = (addresses[0]['longitude'] as num?)?.toDouble();
            _isLocationFromDB = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching existing address: $e');
    }
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVisitTypeSelector(),
            const SizedBox(height: 12),
            const Text(
              'Schedule Your Visit',
              style: TextStyle(
                fontSize: 34 / 2,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Book a convenient time for your dental care',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            _buildEmergencyCard(),
            const SizedBox(height: 14),
            _buildStepCard(),
            const SizedBox(height: 14),
            _buildDateTimeSection(),
            const SizedBox(height: 12),
            _buildLocationSection(),
            const SizedBox(height: 12),
            _buildBookSlotButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.star, color: Color(0xFFE53935), size: 12),
                    SizedBox(width: 6),
                    Text(
                      'EMERGENCY CARE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC62828),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Experiencing Pain?',
                  style: TextStyle(
                    fontSize: 24 / 2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC62828),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Immediate appointment available for urgent dental\nissues. We prioritize your comfort.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.25,
                    color: Colors.black.withValues(alpha: 0.6),
                  ),
                ),
                 const SizedBox(height : 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.call, size: 14),
                          label: const Text('Call Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF44336),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 42,
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFC62828),
                            side: const BorderSide(color: Color(0xFFE8A5A5)),
                            padding: EdgeInsets.zero,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Book Clinic Visit'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              'assets/images/emerency.png',
              width: 82,
              height: 82,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5F6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE1E7EA)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _visitTypeChip(
              label: 'Clinic Visit',
              icon: Icons.local_hospital_outlined,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _visitTypeChip(
              label: 'Home Visit',
              icon: Icons.home_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _visitTypeChip({required String label, required IconData icon}) {
    final isSelected = _selectedVisitType == label;
    return InkWell(
      onTap: () => setState(() => _selectedVisitType = label),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFDCE4E8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(),
          const SizedBox(height: 12),
          _questionLabel('1. What do you need today?'),
          const SizedBox(height: 8),
          _selectorTile(
            value: _selectedNeed,
            onTap: () => _showOptionsSheet(
              title: 'What do you need today?',
              options: visitReasons,
              onSelected: (value) => setState(() => _selectedNeed = value),
            ),
          ),
          const SizedBox(height: 12),
          _questionLabel('2. Select specific reason'),
          const SizedBox(height: 8),
          _selectorTile(
            value: _selectedReason,
            onTap: () => _showOptionsSheet(
              title: 'Select specific reason',
              options: _specificReasons,
              onSelected: (value) => setState(() => _selectedReason = value),
            ),
          ),
          const SizedBox(height: 12),
          _questionLabel('3. Any additional details? (Optional)'),
          const SizedBox(height: 8),
          Container(
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8EC)),
            ),
            child: TextField(
              controller: _detailsController,
              maxLength: 200,
              maxLines: null,
              expands: true,
              decoration: InputDecoration(
                counterText: '',
                border: InputBorder.none,
                hintText: 'E.g. Mild pain on lower right side,\nbleeding gums, sensitivity etc.',
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withValues(alpha: 0.4),
                ),
                contentPadding: const EdgeInsets.all(12),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 40),
                  child: Icon(Icons.edit_outlined, size: 16, color: AppColors.primary),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_detailsController.text.length}/200',
              style: TextStyle(
                fontSize: 10,
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader() {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Text(
            '1',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'Treatment',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _questionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14 / 1.2,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _selectorTile({required String value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8EC)),
        ),
        child: Row(
          children: [
            const Icon(Icons.assignment_outlined, color: AppColors.primary, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: _isFetchingSlots
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          : _availabilityDays.isEmpty
              ? _buildNoSlotsPlaceholder()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Date header ─────────────────────────────────
                    Row(
                      children: [
                        const Text(
                          'Select Date',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_availabilityDays.length} day${_availabilityDays.length > 1 ? 's' : ''} available',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // ── Date chips ───────────────────────────────────
                    SizedBox(
                      height: 58,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _availabilityDays.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final day = _availabilityDays[index];
                          final isSelected =
                              index == _selectedDateIndex;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedDateIndex = index;
                                bookingData.selectedDate = day.date;
                                _timeSlotsForSelectedDay =
                                    day.slots;
                                bookingData.selectedTime =
                                    day.slots.isNotEmpty
                                        ? day.slots[0]
                                        : null;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 78,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.white,
                                borderRadius:
                                    BorderRadius.circular(12),
                                border: Border.all(
                                    color:
                                        const Color(0xFFE2E8EC)),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _weekdayShort(
                                        day.date.weekday),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${day.date.day} ${_monthShort(day.date.month)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                              .withOpacity(0.9)
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${day.slots.length} slot${day.slots.length > 1 ? 's' : ''}',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: isSelected
                                          ? Colors.white
                                              .withOpacity(0.75)
                                          : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ── Time slots ──────────────────────────────────
                    const Text(
                      'Select Time',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (_timeSlotsForSelectedDay.isEmpty)
                      Center(
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'No slots for this date',
                            style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 13),
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: _timeSlotsForSelectedDay.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 3.2,
                        ),
                        itemBuilder: (context, index) {
                          final time =
                              _timeSlotsForSelectedDay[index];
                          final isSelected =
                              bookingData.selectedTime == time;
                          return InkWell(
                            onTap: () => setState(
                                () => bookingData.selectedTime =
                                    time),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.white,
                                borderRadius:
                                    BorderRadius.circular(10),
                                border: Border.all(
                                    color:
                                        const Color(0xFFE2E8EC)),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                time,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
    );
  }

  Widget _buildNoSlotsPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Icon(Icons.calendar_month_outlined,
              size: 36, color: Colors.grey),
          const SizedBox(height: 8),
          Text(
            'No availability slots found.',
            style:
                TextStyle(fontSize: 13, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Please check back later.',
            style:
                TextStyle(fontSize: 12, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
  Widget _buildLocationSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Service Location',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (_isDetectingLocation)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                InkWell(
                  onTap: _fetchLocationOnly,
                  child: const Row(
                    children: [
                      Icon(Icons.my_location, size: 14, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        'Detect Location',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8EC)),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 18, color: Colors.grey),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _detectedAddress ?? 'Click "Detect Location" to find your address',
                    style: TextStyle(
                      fontSize: 12,
                      color: _detectedAddress != null ? AppColors.textPrimary : Colors.grey,
                      fontWeight: _detectedAddress != null ? FontWeight.w500 : FontWeight.normal,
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

  Future<void> _fetchLocationOnly() async {
    setState(() {
      _isDetectingLocation = true;
      _detectedAddress = null;
      _detectedLat = null;
      _detectedLng = null;
    });
    try {
      final position = await LocationService.getCurrentPosition();
      final address = await LocationService.getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );
      setState(() {
        _detectedAddress = address;
        _detectedLat = position.latitude;
        _detectedLng = position.longitude;
        _isLocationFromDB = false;
      });
    } catch (e) {
      if (!mounted) return;
      _handleLocationError(e);
    } finally {
      if (mounted) setState(() => _isDetectingLocation = false);
    }
  }

  void _handleLocationError(dynamic e) {
    if (e == 'PERMISSION_PERMANENTLY_DENIED') {
      _showLocationDialog(
        title: 'Permission Required',
        content: 'Location permission is permanently denied. Please enable it in settings to continue.',
        buttonLabel: 'Settings',
        onPressed: () => Geolocator.openAppSettings(),
      );
    } else if (e == 'GPS_DISABLED') {
      _showLocationDialog(
        title: 'GPS is Off',
        content: 'Please turn on your location/GPS services to help us find your address.',
        buttonLabel: 'Turn on GPS',
        onPressed: () => Geolocator.openLocationSettings(),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildBookSlotButton() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Slot selected',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.95),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  bookingData.selectedTime ?? 'Select a time',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _isBooking ? null : _bookSlotAndSaveLocation,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              minimumSize: const Size(170, 42),
              elevation: 0,
            ),
            child: _isBooking
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Book your Slot',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.chevron_right_rounded),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _bookSlotAndSaveLocation() async {
    setState(() => _isBooking = true);
    try {
      final userId = await AuthService.getUserId();
      if (userId == null || userId.isEmpty) {
        throw Exception('User session missing. Please login again.');
      }

      if (widget.doctorId == null || widget.doctorId!.isEmpty) {
        throw Exception('No doctor selected.');
      }

      if (bookingData.selectedDate == null || bookingData.selectedTime == null) {
        throw Exception('Please select a date and time.');
      }

      // 1. Mandatory Location Check
      if (_detectedAddress == null || _detectedLat == null || _detectedLng == null) {
        // Show professional prompt if they haven't detected location yet
        await _showMandatoryLocationPrompt(userId: userId);
        
        // Stop the booking flow here! The user just provided their location,
        // so we wait for them to explicitly click the "Book your Slot" button again.
        setState(() => _isBooking = false);
        return;
      }

      // We now have a location in state (either from DB, or just fetched)
      double lat = _detectedLat!;
      double lng = _detectedLng!;
      String addressText = _detectedAddress!;

      // 3. Save to backend ONLY IF it's a new location that isn't in the DB yet
      if (!_isLocationFromDB) {
        final saveResponse = await ApiService.saveUserLocation(
          userId: userId,
          latitude: lat,
          longitude: lng,
          addressText: addressText,
        );

        if (saveResponse.statusCode != 201 && saveResponse.statusCode != 200) {
          throw Exception('Failed to save location.');
        }
        
        // Mark as saved so we don't save it again if they book another slot without leaving the page
        _isLocationFromDB = true;
      }

      // 4. Create the booking!
      final bookingResponse = await ApiService.createBooking(
        doctorId: widget.doctorId!,
        visitType: _selectedVisitType,
        treatment: {
          'type': _selectedNeed,
          'reason': _selectedReason,
          'details': _detailsController.text,
          'date': bookingData.selectedDate!.toIso8601String(),
          'time': bookingData.selectedTime,
        },
        location: {
          'lat': lat,
          'lng': lng,
          'addressText': addressText,
        },
      );

      if (bookingResponse.statusCode != 201 && bookingResponse.statusCode != 200) {
        final errorMsg = jsonDecode(bookingResponse.body)['message'] ?? 'Failed to create booking';
        throw Exception(errorMsg);
      }

      if (!mounted) return;
      _showConfirmationDialog(addressText);
    } catch (e) {
      if (!mounted) return;
      if (e == 'PERMISSION_PERMANENTLY_DENIED') {
        _showLocationDialog(
          title: 'Permission Required',
          content: 'Location permission is permanently denied. Please enable it in settings to continue.',
          buttonLabel: 'Settings',
          onPressed: () => Geolocator.openAppSettings(),
        );
      } else if (e == 'GPS_DISABLED') {
        _showLocationDialog(
          title: 'GPS is Off',
          content: 'Please turn on your location/GPS services to help us find your address.',
          buttonLabel: 'Turn on GPS',
          onPressed: () => Geolocator.openLocationSettings(),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  /// Shows the mandatory location prompt and returns true if location was saved
  Future<bool> _showMandatoryLocationPrompt({required String userId}) async {
    bool locationSaved = false;
    await showModalBottomSheet(
      context: context,
      isDismissible: false, // Force them to choose
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Location Required',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'To book your appointment, we need your current location for the dentist to visit you.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF42474E), height: 1.5),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    final position = await LocationService.getCurrentPosition();
                    final address = await LocationService.getAddressFromLatLng(
                      position.latitude,
                      position.longitude,
                    );
                    setState(() {
                      _detectedAddress = address;
                      _detectedLat = position.latitude;
                      _detectedLng = position.longitude;
                      _isLocationFromDB = false;
                    });
                    locationSaved = true;
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    if (context.mounted) _handleLocationError(e);
                  }
                },
                icon: const Icon(Icons.my_location, size: 20),
                label: const Text('Get Current Location'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel Booking', style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
    return locationSaved;
  }

  void _showLocationDialog({
    required String title,
    required String content,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              onPressed();
              Navigator.pop(context);
            },
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }

  String _weekdayShort(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  void _showConfirmationDialog(String address) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 48),
            SizedBox(height: 12),
            Text('Booking Confirmed!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Your appointment has been successfully booked.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Location for Service:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              address,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                _resetBookingPage(); // Refresh page state
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Great!'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _resetBookingPage() {
    setState(() {
      _selectedNeed = 'General Checkup';
      _selectedReason = 'Teeth Cleaning';
      _selectedVisitType = widget.initialVisitType ?? 'Clinic Visit';
      _detailsController.clear();
      bookingData.selectedTime = null;
    });
    // Re-fetch availability to get fresh slots
    _fetchAvailability();
  }

  void _showOptionsSheet({
    required String title,
    required List<String> options,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...options.map(
                (item) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(item),
                  onTap: () {
                    onSelected(item);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
