import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_theme.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double _latitude = 30.0444;
  double _longitude = 31.2357;
  String _locationLabel = 'القاهرة، مصر (افتراضي)';
  bool _loadingLocation = true;
  late double _qiblaDirection;

  @override
  void initState() {
    super.initState();
    _qiblaDirection = Qibla(Coordinates(_latitude, _longitude)).direction;
    _resolveLocation();
  }

  Future<void> _resolveLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted) setState(() => _loadingLocation = false);
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) setState(() => _loadingLocation = false);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (mounted) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
          _locationLabel = 'موقعك الحالي (GPS)';
          _qiblaDirection = Qibla(Coordinates(_latitude, _longitude)).direction;
          _loadingLocation = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بوصلة القبلة'),
        actions: [
          IconButton(
            tooltip: 'تحديث الموقع',
            onPressed: () {
              setState(() => _loadingLocation = true);
              _resolveLocation();
            },
            icon: _loadingLocation
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.cream,
                    ),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(Icons.explore_rounded,
                    color: AppColors.emerald, size: 30),
                title: Text(_locationLabel),
                subtitle: Text(
                  'زاوية القبلة من الشمال: ${_qiblaDirection.toStringAsFixed(1)}°',
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: StreamBuilder<CompassEvent>(
                stream: FlutterCompass.events,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'تعذّر الوصول إلى مستشعر البوصلة في هذا الجهاز.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data?.heading == null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.compass_calibration_outlined,
                            size: 64,
                            color: AppColors.gold.withOpacity(0.8),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'حرّك الهاتف بشكل رقم 8 لمعايرة البوصلة،\nأو تأكد من وجود مستشعر مغناطيسي في الجهاز.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, height: 1.6),
                          ),
                        ],
                      ),
                    );
                  }

                  final heading = snapshot.data!.heading!;
                  final diff = ((_qiblaDirection - heading + 540) % 360) - 180;
                  final isAligned = diff.abs() <= 5.0;
                  final needleAngle =
                      ((_qiblaDirection - heading) * (math.pi / 180));

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: isAligned
                              ? AppColors.emerald
                              : AppColors.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isAligned
                                ? AppColors.gold
                                : AppColors.gold.withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          isAligned
                              ? 'أنت متجه نحو القبلة الشريفة'
                              : diff > 0
                                  ? 'استدر يميناً بمقدار ${diff.abs().toStringAsFixed(0)}°'
                                  : 'استدر يساراً بمقدار ${diff.abs().toStringAsFixed(0)}°',
                          style: TextStyle(
                            color:
                                isAligned ? AppColors.cream : AppColors.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 260,
                            height: 260,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.emerald.withOpacity(0.08),
                              border: Border.all(
                                color: isAligned
                                    ? AppColors.emerald
                                    : AppColors.gold,
                                width: isAligned ? 4 : 2.5,
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle: -heading * (math.pi / 180),
                            child: const SizedBox(
                              width: 240,
                              height: 240,
                              child: Stack(
                                children: [
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: Padding(
                                      padding: EdgeInsets.only(top: 10),
                                      child: Text(
                                        'ش',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.redAccent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 10),
                                      child: Text('ج'),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Padding(
                                      padding: EdgeInsets.only(right: 12),
                                      child: Text('ق'),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: EdgeInsets.only(left: 12),
                                      child: Text('غ'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle: needleAngle,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.navigation_rounded,
                                  size: 84,
                                  color: isAligned
                                      ? AppColors.emerald
                                      : AppColors.gold,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'الكعبة',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
