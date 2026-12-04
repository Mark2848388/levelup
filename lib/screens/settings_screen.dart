import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_provider.dart';
import 'achievements_screen.dart';
import 'challenges_screen.dart';
import 'leaderboard_screen.dart';
import 'notes_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primary.withOpacity(0.3),
                  child: Text(
                    user.username[0].toUpperCase(),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user.username, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                Text('Уровень ${user.level} · ${user.rank}', style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text('ID: #${user.id.hashCode.abs() % 100000}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _section('Прогресс'),
          _tile(Icons.emoji_events_outlined, 'Достижения', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen()));
          }),
          _tile(Icons.military_tech_outlined, 'Ранг и уровень', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen()));
          }),
          _tile(Icons.leaderboard_outlined, 'Лидерборд', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen()));
          }),
          _tile(Icons.sports_kabaddi, 'Челленджи', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ChallengesScreen()));
          }),
          _tile(Icons.notes_outlined, 'Заметки', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesScreen()));
          }),
          const SizedBox(height: 12),
          _section('Настройки'),
          _tile(Icons.notifications_outlined, 'Уведомления', trailing: Switch(
            value: true,
            onChanged: (_) {},
            activeColor: AppColors.primary,
          )),
          _tile(Icons.palette_outlined, 'Тема оформления', trailing: const Text('Тёмная', style: TextStyle(color: AppColors.textMuted, fontSize: 13))),
          _tile(Icons.language, 'Язык', trailing: const Text('Русский', style: TextStyle(color: AppColors.textMuted, fontSize: 13))),
          _tile(Icons.lock_outline, 'Конфиденциальность'),
          _tile(Icons.help_outline, 'Поддержка'),
          _tile(Icons.info_outline, 'О приложении'),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.read<AppProvider>().logout(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Выйти из аккаунта'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }

  Widget _tile(IconData icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
