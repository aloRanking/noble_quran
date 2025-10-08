import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/core/utils/helper_methods.dart';
import 'package:noble_quran/data/prayer_times_calculator.dart';
import 'package:noble_quran/domain/services/location_service.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  Map<String, DateTime>? _prayerTimes;
  String countdownText = "";
  String selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  double latitude = 0.0;
  double longitude = 0.0;
  double timezoneOffset = 0.0;
  int dayCount = 1;
  final ThemeController _themeController = Get.find();
  final box = GetStorage();
  Map<String, bool> prayerStatus = {};

  @override
  void initState() {
    super.initState();
    _getPrayerTimes();
  }

  Future<void> _getPrayerTimes() async {
    final locationInfo = await LocationService.getUserLocation(context);
    if (locationInfo == null) return;

    latitude = locationInfo.latitude;
    longitude = locationInfo.longitude;
    timezoneOffset = locationInfo.timezoneOffset;

    final calc = PrayerTimesCalculator(
      latitude: latitude,
      longitude: longitude,
      timezoneOffset: timezoneOffset,
    );

    final times = calc.getPrayerTimes(DateTime.parse(selectedDate));

    setState(() {
      _prayerTimes = times;
      _loadPrayerStatus();
    });

    _updateCountdown();
  }

  void _loadPrayerStatus() {
    // Load saved prayer states for this date
    prayerStatus = {};
    if (_prayerTimes != null) {
      for (var key in _prayerTimes!.keys) {
        String storageKey = "${selectedDate}_$key";
        prayerStatus[key] = box.read(storageKey) ?? false;
      }
    }
  }

  void _togglePrayer(String prayer, bool value) {
    setState(() {
      prayerStatus[prayer] = value;
      String storageKey = "${selectedDate}_$prayer";
      box.write(storageKey, value);
    });
  }

  int _getCompletedCount() {
    return prayerStatus.values.where((done) => done).length;
  }

  void _updateCountdown() {
    if (_prayerTimes == null) return;

    final nextPrayer = getNextPrayer(_prayerTimes!);
    if (nextPrayer != null) {
      final diff = nextPrayer.value.difference(DateTime.now());
      setState(() {
        countdownText = "${formatDuration(diff)}";
      });
    } else {
      setState(() {
        countdownText = "All prayers done for today";
      });
    }
  }

  void _changeDate(int days) {
    final newDate = DateTime.now().add(Duration(days: days));
    setState(() {
      selectedDate = DateFormat('yyyy-MM-dd').format(newDate);
      _prayerTimes = null;
    });

    final calc = PrayerTimesCalculator(
      latitude: latitude,
      longitude: longitude,
      timezoneOffset: timezoneOffset,
    );

    final times = calc.getPrayerTimes(newDate);
    setState(() {
      _prayerTimes = times;
      _loadPrayerStatus(); // reset/load for the new date
    });
    _updateCountdown();
  }

  void _previousDay() {
    _changeDate(--dayCount);
  }

  void _nextDay() {
    _changeDate(++dayCount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Prayer Times')),
        body: SafeArea(
            child: _prayerTimes == null
                ? const Center(child: CircularProgressIndicator())
                : Column(children: [
                    Row(
                      children: [
                        SizedBox(width: 16),
                        Text(
                          DateFormat('EE, d MMMM y')
                              .format(DateTime.parse(selectedDate)),
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Spacer(),
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, size: 16),
                          onPressed: () {
                            _previousDay();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios, size: 16),
                          onPressed: () {
                            _nextDay();
                          },
                        ),
                      ],
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          //next prayer and progreessbar for prayed salah
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 150,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _themeController
                                          .theme.value.primaryColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          getNextPrayer(_prayerTimes!) != null
                                              ? MainAxisAlignment.start
                                              : MainAxisAlignment.center,
                                      children: [
                                        if (getNextPrayer(_prayerTimes!) !=
                                            null) ...[
                                          const Text(
                                            "Next",
                                            style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w400),
                                          ),
                                          Text(
                                            getNextPrayer(_prayerTimes!)?.key ??
                                                "N/A",
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                            DateFormat('hh:mm a').format(
                                                getNextPrayer(_prayerTimes!)!
                                                    .value),
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            countdownText,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w400),
                                          ),
                                        ] else
                                          Center(
                                            child: Text(
                                              countdownText,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                          )
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 8,
                                ),
                                Expanded(
                                  child: Container(
                                    height: 150,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: _themeController
                                              .theme.value.primaryColor),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        CircularProgressIndicator(
                                          value: _getCompletedCount() / 5,
                                          strokeWidth: 12,
                                          backgroundColor: Colors.black54,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            _themeController
                                                .theme.value.primaryColor,
                                          ),
                                        ),
                                        Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "${_getCompletedCount()}/5",
                                                style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              Text(
                                                "prayed",
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          ListView(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            children: _prayerTimes!.entries.map((entry) {
                              final isChecked =
                                  prayerStatus[entry.key] ?? false;
                              return GestureDetector(
                                onTap: () =>
                                    _togglePrayer(entry.key, !isChecked),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  margin: const EdgeInsets.only(bottom: 6),
                                  decoration: BoxDecoration(
                                    color: isChecked
                                        ? _themeController
                                            .theme.value.primaryColor
                                        : null,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: isChecked,
                                        onChanged: (val) {
                                          if (val != null)
                                            _togglePrayer(entry.key, val);
                                        },
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          entry.key,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        DateFormat('hh:mm a')
                                            .format(entry.value),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    )
                  ])));
  }
}
