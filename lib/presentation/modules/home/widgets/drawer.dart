import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/presentation/modules/prayerTimes/prayer_times.dart';
import 'package:noble_quran/presentation/modules/settings/settings_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Drawer(
        
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 100,
              child: DrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                ),
                child: Text(
                  'The Noble Quran',
                  style: TextStyle(
                    //color: Colors.white,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Home'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: Icon(Icons.access_time),
              title: Text('Prayer times'),
              onTap: () {
                Get.back();//closes the drawer
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => PrayerTimesScreen()));
              },
            ),
           ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.of(context).pop();//closes the drawer
              Get.to(()=>SettingsScreen());
            },
          ),
            ListTile(
              leading: Icon(Icons.info),
              title: Text('About'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'The Noble Quran',
                  applicationVersion: '1.0.0',
                  applicationLegalese:
                      '© 2025 The Noble Quran. All rights reserved.',
                );
              },
            ),
          ],
        ),
      
    ));
  }
}