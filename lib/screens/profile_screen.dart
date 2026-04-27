import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../utils/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _dailyReminderOn = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 19, minute: 0);

  Future<void> _toggleDailyReminder(bool v) async {
    setState(() => _dailyReminderOn = v);
    if (v) {
      await NotificationService.scheduleDailyReminder(
        hour: _reminderTime.hour,
        minute: _reminderTime.minute,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Reminder harian aktif pukul ${_reminderTime.format(context)}'),
          ),
        );
      }
    } else {
      await NotificationService.cancelAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder harian dimatikan')),
        );
      }
    }
  }

  Future<void> _pickReminderTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (c, w) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: kPrimaryColor,
            surface: kSurfaceColor,
          ),
        ),
        child: w!,
      ),
    );
    if (t == null) return;
    setState(() => _reminderTime = t);
    if (_dailyReminderOn) {
      await NotificationService.scheduleDailyReminder(
        hour: t.hour,
        minute: t.minute,
      );
    }
  }

  Future<void> _testNotification() async {
    await NotificationService.showInstant(
      title: '🎮 Tes Notifikasi',
      body: 'Notifikasi E-Sport Tracker berfungsi dengan baik!',
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: kSurfaceColor,
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu harus login ulang untuk mengakses data.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal', style: TextStyle(color: kMutedColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Keluar', style: TextStyle(color: kLossColor)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      if (!mounted) return;
      await context.read<AuthService>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PROFIL'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          Center(
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [kPrimaryColor, kAccentColor],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kPrimaryColor.withOpacity(0.4),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      (user?.displayName ?? user?.email ?? 'G')
                          .substring(0, 1)
                          .toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.displayName ?? 'Gamer',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(color: kMutedColor, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _sectionHeader('NOTIFIKASI'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active,
                      color: kPrimaryColor),
                  title: const Text('Reminder Harian',
                      style: TextStyle(color: kTextColor)),
                  subtitle: Text(
                    'Pukul ${_reminderTime.format(context)}',
                    style: const TextStyle(color: kMutedColor, fontSize: 12),
                  ),
                  value: _dailyReminderOn,
                  activeColor: kPrimaryColor,
                  onChanged: _toggleDailyReminder,
                ),
                const Divider(height: 1, color: kBgColor),
                ListTile(
                  leading: const Icon(Icons.schedule, color: kPrimaryColor),
                  title: const Text('Ubah Jam Reminder',
                      style: TextStyle(color: kTextColor)),
                  trailing: Text(
                    _reminderTime.format(context),
                    style: const TextStyle(color: kMutedColor),
                  ),
                  onTap: _pickReminderTime,
                ),
                const Divider(height: 1, color: kBgColor),
                ListTile(
                  leading: const Icon(Icons.send, color: kPrimaryColor),
                  title: const Text('Tes Notifikasi',
                      style: TextStyle(color: kTextColor)),
                  subtitle: const Text('Kirim notifikasi sekarang',
                      style: TextStyle(color: kMutedColor, fontSize: 12)),
                  onTap: _testNotification,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionHeader('TENTANG APP'),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info_outline, color: kPrimaryColor),
                  title: Text('Versi', style: TextStyle(color: kTextColor)),
                  trailing: Text('1.0.0', style: TextStyle(color: kMutedColor)),
                ),
                const Divider(height: 1, color: kBgColor),
                const ListTile(
                  leading: Icon(Icons.school, color: kPrimaryColor),
                  title:
                      Text('Mata Kuliah', style: TextStyle(color: kTextColor)),
                  subtitle: Text('Pemrograman Perangkat Bergerak · ITS',
                      style: TextStyle(color: kMutedColor, fontSize: 12)),
                ),
                const Divider(height: 1, color: kBgColor),
                ListTile(
                  leading: const Icon(Icons.cloud_done, color: kPrimaryColor),
                  title: const Text('Backend',
                      style: TextStyle(color: kTextColor)),
                  subtitle: const Text('Firebase Auth + Cloud Firestore',
                      style: TextStyle(color: kMutedColor, fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: kLossColor,
              foregroundColor: Colors.white,
            ),
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('LOGOUT'),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
      child: Text(
        text,
        style: const TextStyle(
          color: kMutedColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
