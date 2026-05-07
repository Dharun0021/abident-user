import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:abident_application/core/services/location_service.dart';
import 'package:abident_application/core/services/api_service.dart';
import 'package:abident_application/core/services/auth_service.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  // ── State ────────────────────────────────────────────────────
  bool _isFetching = false;
  bool _isSaving = false;
  String? _error;
  String? _successMessage;

  Position? _position;
  String _addressText = '';

  // ── Fetch GPS location ───────────────────────────────────────
  Future<void> _fetchLocation() async {
    setState(() {
      _isFetching = true;
      _error = null;
      _successMessage = null;
    });

    try {
      final position = await LocationService.getCurrentPosition();
      final address = await LocationService.getAddressFromLatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _position = position;
        _addressText = address;
      });
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => _isFetching = false);
    }
  }

  // ── Save to backend ──────────────────────────────────────────
  Future<void> _saveAddress() async {
    if (_position == null) return;

    setState(() {
      _isSaving = true;
      _error = null;
      _successMessage = null;
    });

    try {
      // Get userId saved after login (from SharedPreferences)
      final userId = await AuthService.getUserId();
      if (userId == null || userId.isEmpty) {
        throw Exception('User not logged in. Please login again.');
      }

      final response = await ApiService.saveUserLocation(
        userId: userId,
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        addressText: _addressText,
      );

      if (response.statusCode == 201) {
        setState(() => _successMessage = 'Address saved successfully! ✅');
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? 'Failed to save address');
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // ── UI ───────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1A),
        elevation: 0,
        title: Text(
          'Set Your Location',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ────────────────────────────────────────
              Text(
                'We need your location',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the button below to fetch your current GPS location automatically.',
                style: GoogleFonts.outfit(
                  color: Colors.white54,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 36),

              // ── Location Card ─────────────────────────────────
              _LocationCard(
                position: _position,
                addressText: _addressText,
                isFetching: _isFetching,
              ),

              const SizedBox(height: 24),

              // ── Error / Success ────────────────────────────────
              if (_error != null)
                _StatusBanner(message: _error!, isError: true),
              if (_successMessage != null)
                _StatusBanner(message: _successMessage!, isError: false),

              const Spacer(),

              // ── Get Location Button ────────────────────────────
              _GradientButton(
                label: _isFetching ? 'Fetching GPS…' : 'Get My Location',
                icon: Icons.my_location_rounded,
                onPressed: _isFetching ? null : _fetchLocation,
                isLoading: _isFetching,
              ),

              const SizedBox(height: 12),

              // ── Save Button ────────────────────────────────────
              _GradientButton(
                label: _isSaving ? 'Saving…' : 'Save Address',
                icon: Icons.save_rounded,
                isPrimary: false,
                onPressed: (_position == null || _isSaving) ? null : _saveAddress,
                isLoading: _isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Location Card Widget
// ─────────────────────────────────────────────────────────────────────────────
class _LocationCard extends StatelessWidget {
  final Position? position;
  final String addressText;
  final bool isFetching;

  const _LocationCard({
    required this.position,
    required this.addressText,
    required this.isFetching,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: isFetching
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            )
          : position == null
              ? Row(
                  children: [
                    const Icon(Icons.location_off_rounded,
                        color: Colors.white30, size: 32),
                    const SizedBox(width: 16),
                    Text(
                      'No location fetched yet',
                      style: GoogleFonts.outfit(
                          color: Colors.white38, fontSize: 15),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: Color(0xFF6C63FF), size: 28),
                        const SizedBox(width: 10),
                        Text(
                          'Location Detected',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF6C63FF),
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      addressText,
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _CoordChip(
                            label: 'Lat',
                            value: position!.latitude.toStringAsFixed(5)),
                        const SizedBox(width: 8),
                        _CoordChip(
                            label: 'Lng',
                            value: position!.longitude.toStringAsFixed(5)),
                      ],
                    ),
                  ],
                ),
    );
  }
}

class _CoordChip extends StatelessWidget {
  final String label;
  final String value;

  const _CoordChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF6C63FF).withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
      ),
      child: Text(
        '$label: $value',
        style: GoogleFonts.outfit(
          color: const Color(0xFF6C63FF),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Status Banner
// ─────────────────────────────────────────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const _StatusBanner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isError
            ? Colors.red.withOpacity(0.1)
            : Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError
              ? Colors.red.withOpacity(0.4)
              : Colors.green.withOpacity(0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? Colors.redAccent : Colors.greenAccent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.outfit(
                color: isError ? Colors.redAccent : Colors.greenAccent,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gradient Button
// ─────────────────────────────────────────────────────────────────────────────
class _GradientButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isPrimary;

  const _GradientButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = isPrimary
        ? const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF9B59FF)],
          )
        : const LinearGradient(
            colors: [Color(0xFF2D2D4E), Color(0xFF3A3A60)],
          );

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedOpacity(
        opacity: onPressed == null ? 0.4 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                label,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
