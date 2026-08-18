import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  final ThemeMode currentTheme;
  final Function(ThemeMode) onThemeChanged;

  const SettingsPage({
    super.key,
    required this.currentTheme,
    required this.onThemeChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late ThemeMode selectedTheme;

  @override
  void initState() {
    super.initState();

    selectedTheme = widget.currentTheme;
  }

  void selectTheme(ThemeMode mode) {
    setState(() {
      selectedTheme = mode;
    });

    widget.onThemeChanged(mode);
  }

  String getThemeName(ThemeMode mode) {
    if (mode == ThemeMode.light) {
      return 'Light';
    }

    if (mode == ThemeMode.dark) {
      return 'Dark';
    }

    return 'System Default';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
      ),

      body: ListView(
        children: [
          const SizedBox(height: 10),

          // Appearance
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Text(
              'Appearance',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5146D8),
              ),
            ),
          ),

          // Light Theme
          ListTile(
            leading: const Icon(Icons.light_mode_outlined),
            title: const Text('Light Theme'),
            subtitle: const Text('Use light appearance'),
            trailing: Radio<ThemeMode>(
              value: ThemeMode.light,
              groupValue: selectedTheme,
              onChanged: (value) {
                if (value != null) {
                  selectTheme(value);
                }
              },
            ),
            onTap: () {
              selectTheme(ThemeMode.light);
            },
          ),

          // Dark Theme
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Theme'),
            subtitle: const Text('Use dark appearance'),
            trailing: Radio<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: selectedTheme,
              onChanged: (value) {
                if (value != null) {
                  selectTheme(value);
                }
              },
            ),
            onTap: () {
              selectTheme(ThemeMode.dark);
            },
          ),

          // System Default
          ListTile(
            leading: const Icon(Icons.settings_suggest_outlined),
            title: const Text('System Default'),
            subtitle: const Text('Follow device theme'),
            trailing: Radio<ThemeMode>(
              value: ThemeMode.system,
              groupValue: selectedTheme,
              onChanged: (value) {
                if (value != null) {
                  selectTheme(value);
                }
              },
            ),
            onTap: () {
              selectTheme(ThemeMode.system);
            },
          ),

          const Divider(height: 30),

          // About
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Text(
              'About',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5146D8),
              ),
            ),
          ),

          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('App Version'),
            subtitle: Text('1.0'),
          ),

          const ListTile(
            leading: Icon(Icons.apps_outlined),
            title: Text('Contact Management'),
            subtitle: Text('Simple and easy contact manager'),
          ),

          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Current Theme'),
            subtitle: Text(getThemeName(selectedTheme)),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
