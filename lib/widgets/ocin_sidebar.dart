import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../services/account_service.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';

/// Tombol menu kecil untuk membuka sidebar.
class SidebarMenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const SidebarMenuButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: OcinColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: OcinColors.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.menu_rounded,
            color: OcinColors.ink,
            size: 22,
          ),
        ),
      ),
    );
  }
}

/// Sidebar utama Ocin: semua fitur dikumpulkan di satu tempat.
class OcinSidebar extends StatelessWidget {
  final PreferencesService prefs;
  final AccountService accounts;
  final int currentTab;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onChat;
  final VoidCallback onAchievements;
  final VoidCallback onShop;
  final VoidCallback onDailyQuest;
  final VoidCallback onNotifications;
  final VoidCallback onSettings;

  const OcinSidebar({
    super.key,
    required this.prefs,
    required this.accounts,
    required this.currentTab,
    required this.onSelectTab,
    required this.onChat,
    required this.onAchievements,
    required this.onShop,
    required this.onDailyQuest,
    required this.onNotifications,
    required this.onSettings,
  });

  void _go(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final level = GamificationService.levelForXp(prefs.quizXp);
    final division = divisionForLevel(level);
    final photo = prefs.profilePhotoPath;

    return Drawer(
      width: 300,
      backgroundColor: OcinColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [OcinColors.cream, OcinColors.navy],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: OcinColors.surfaceWarm,
                      backgroundImage: photo != null
                          ? FileImage(File(photo))
                          : null,
                      child: photo == null
                          ? const Icon(
                              Icons.person_rounded,
                              color: OcinColors.muted,
                              size: 28,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prefs.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: OcinColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Lv $level · ${division.label}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: OcinColors.lilac,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: OcinColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: OcinColors.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.bolt_rounded,
                        size: 18,
                        color: OcinColors.amber,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${prefs.quizXp} XP',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: OcinColors.ink,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        prefs.isPremium ? 'Premium' : 'Gratis',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: prefs.isPremium
                              ? OcinColors.amber
                              : OcinColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  children: [
                    _group('Jelajahi'),
                    _item(
                      context,
                      icon: Icons.home_rounded,
                      label: 'Beranda',
                      selected: currentTab == 0,
                      onTap: () => _go(context, () => onSelectTab(0)),
                    ),
                    _item(
                      context,
                      icon: Icons.menu_book_rounded,
                      label: 'Learn',
                      selected: currentTab == 1,
                      onTap: () => _go(context, () => onSelectTab(1)),
                    ),
                    _item(
                      context,
                      icon: Icons.rocket_launch_rounded,
                      label: 'Eksplore',
                      selected: currentTab == 2,
                      onTap: () => _go(context, () => onSelectTab(2)),
                    ),
                    _item(
                      context,
                      icon: Icons.person_rounded,
                      label: 'Account',
                      selected: currentTab == 3,
                      onTap: () => _go(context, () => onSelectTab(3)),
                    ),
                    const SizedBox(height: 6),
                    _group('Cepat'),
                    _item(
                      context,
                      icon: Icons.chat_bubble_rounded,
                      label: 'Chat Ocin',
                      onTap: () => _go(context, onChat),
                    ),
                    _item(
                      context,
                      icon: Icons.emoji_events_rounded,
                      label: 'Achievments',
                      onTap: () => _go(context, onAchievements),
                    ),
                    _item(
                      context,
                      icon: Icons.storefront_rounded,
                      label: 'Shop',
                      onTap: () => _go(context, onShop),
                    ),
                    _item(
                      context,
                      icon: Icons.task_alt_rounded,
                      label: 'Daily Quest',
                      onTap: () => _go(context, onDailyQuest),
                    ),
                    const SizedBox(height: 6),
                    _group('Lainnya'),
                    _item(
                      context,
                      icon: Icons.notifications_rounded,
                      label: 'Notifikasi',
                      onTap: () => _go(context, onNotifications),
                    ),
                    _item(
                      context,
                      icon: Icons.settings_rounded,
                      label: 'Pengaturan',
                      onTap: () => _go(context, onSettings),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                child: Text(
                  'Ocin · Belajar astronomi dengan santai',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: OcinColors.muted.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
    child: Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 10,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w800,
        color: OcinColors.muted.withValues(alpha: 0.7),
      ),
    ),
  );

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        key: Key('sidebar-$label'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? OcinColors.amber.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? OcinColors.amber.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? OcinColors.amber : OcinColors.muted,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? OcinColors.ink : OcinColors.muted,
                ),
              ),
              const Spacer(),
              if (selected)
                const Icon(Icons.circle, size: 6, color: OcinColors.amber),
            ],
          ),
        ),
      ),
    );
  }
}
