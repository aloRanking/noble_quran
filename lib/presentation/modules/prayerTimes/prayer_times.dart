import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:intl/intl.dart';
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
  String selectedDate = DateFormat('EE, d MMMM y').format(DateTime.now());
  double latitude = 0.0;
  double longitude = 0.0;
  double timezoneOffset = 0.0;
  int dayCount = 1;

  @override
  void initState() {
    super.initState();
    _getPrayerTimes();
  }

  Future<void> _getPrayerTimes() async {
    final locationInfo = await LocationService.getUserLocation(context);
    if (locationInfo == null) return;

    debugPrint(
        "Location: ${locationInfo.latitude}, ${locationInfo.longitude}, Timezone Offset: ${locationInfo.timezoneOffset}");
    latitude = locationInfo.latitude;
    longitude = locationInfo.longitude;
    timezoneOffset = locationInfo.timezoneOffset;

    final calc = PrayerTimesCalculator(
      latitude: latitude,
      longitude: longitude,
      timezoneOffset: timezoneOffset,
    );

    final times = calc.getPrayerTimes(DateTime.now());

    setState(() {
      _prayerTimes = times;
    });

    debugPrint("Prayer Times: $_prayerTimes");
    _updateCountdown();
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
      selectedDate = DateFormat('EE, d MMMM y').format(newDate);
      _prayerTimes = null; // Clear current times
    });

    // final locationInfo = LocationService.getUserLocation(context);
    // if (locationInfo == null) return;

    final calc = PrayerTimesCalculator(
      latitude: latitude,
      longitude: longitude,
      timezoneOffset: timezoneOffset,
    );

    final times = calc.getPrayerTimes(newDate);
    setState(() {
      _prayerTimes = times;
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
            : Column(
                children: [
                 
                  Row(
                    children: [
                       SizedBox(width: 16),
                      Text(
                        selectedDate,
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
                  
                  // Countdown

                  
                  Expanded(
                    child: ListView(
                      children: [
  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(children: [
                      Container(
                        height: 150,
                        width: 200,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: getNextPrayer( _prayerTimes!)!=null? MainAxisAlignment.start:MainAxisAlignment.center,
                          children: [
                           
                           if (getNextPrayer( _prayerTimes!)!=null)...[
                             const Text(
                              "Next",
                              style: TextStyle(
                                  fontSize: 10,
                                  
                                  fontWeight: FontWeight.w400),
                            ),
Text(
                              getNextPrayer(_prayerTimes!)?.key ?? "N/A",
                              style: const TextStyle(
                                  fontSize: 14,
                                  
                                  fontWeight: FontWeight.w500),
                            ),
                            
                            Text(
                              DateFormat('hh:mm a').format(getNextPrayer(_prayerTimes!)!.value),
                              style: const TextStyle(
                                  fontSize: 18,
                                  
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              countdownText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 10,
                                  
                                  fontWeight: FontWeight.w400),
                            ),
                           ]else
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
                        
                      )
                      
                    
                    ],),
                  ),

                  ListView(
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    children: _prayerTimes!.entries.map((entry) {
                      return ListTile(
                        title: Text(entry.key),
                        trailing: Text(
  DateFormat('hh:mm a').format(entry.value), 
  style: const TextStyle(fontWeight: FontWeight.w500),
),
                      );
                    }).toList(),
                  ),
                     

                       
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
