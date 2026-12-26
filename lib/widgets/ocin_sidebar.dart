import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../services/account_service.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import 'observatory.dart';

/// Tombol menu kecil untuk membuka sidebar.
class SidebarMenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const SidebarMenuButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: OcinColors.surface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.menu_rounded, color: OcinColors.ink, size: 22),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: OcinColors.amber,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sidebar Ocin: panel kokpit observatorium untuk fitur pendukung.
/// Navigasi utama (Beranda, Learn, Eksplore, Account) ada di bottom nav.
class OcinSidebar extends StatelessWidget {
  final PreferencesService prefs;
  final AccountService accounts;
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
    final progress = GamificationService.progressToNext(prefs.quizXp);

    return Drawer(
      width: 304,
      backgroundColor: OcinColors.navy,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(30)),
      ),
      child: ObservatoryBackdrop(
        mood: SkyMood.night,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: OcinColors.amber,
                        boxShadow: [
                          BoxShadow(
                            color: OcinColors.amber.withValues(alpha: 0.8),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(child: HudLabel('KABIN OBSERVATORI')),
                    const HudLabel('SEKTOR 7', fontSize: 8.5),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: GlassPanel(
                  radius: 22,
                  padding: const EdgeInsets.all(12),
                  tint: OcinColors.amber,
                  borderColor: OcinColors.amber.withValues(alpha: 0.28),
                  hudCorners: true,
                  child: Row(
                    children: [
                      GlowRing(
                        progress: progress,
                        size: 64,
                        strokeWidth: 4,
                        color: OcinColors.amber,
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: OcinColors.surfaceWarm,
                          backgroundImage: photo != null
                              ? FileImage(File(photo))
                              : null,
                          child: photo == null
                              ? const Icon(
                                  Icons.person_rounded,
                                  color: OcinColors.muted,
                                  size: 24,
                                )
                              : null,
                        ),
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
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: OcinColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'LEVEL $level · ${division.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 9.5,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w600,
                                color: OcinColors.lilac,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.bolt_rounded,
                                  size: 15,
                                  color: OcinColors.amber,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${prefs.quizXp} XP',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: OcinColors.ink,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: prefs.isPremium
                                        ? OcinColors.amber.withValues(
                                            alpha: 0.18,
                                          )
                                        : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: prefs.isPremium
                                          ? OcinColors.amber.withValues(
                                              alpha: 0.55,
                                            )
                                          : Colors.white.withValues(
                                              alpha: 0.12,
                                            ),
                                    ),
                                  ),
                                  child: Text(
                                    prefs.isPremium ? 'PREMIUM' : 'GRATIS',
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 8,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w600,
                                      color: prefs.isPremium
                                          ? OcinColors.amber
                                          : OcinColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _group('Ruang Cepat'),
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
                      const SizedBox(height: 4),
                      _group('Sistem'),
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
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.sensors_rounded,
                          size: 12,
                          color: OcinColors.amber,
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: HudLabel(
                            'SEKTOR 7 · LINTASAN BINTANG',
                            fontSize: 8.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ocin · Belajar astronomi dengan santai',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: OcinColors.muted.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
    child: Row(
      children: [
        HudLabel(title.toUpperCase(), fontSize: 9),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ],
    ),
  );

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: GestureDetector(
        key: Key('sidebar-$label'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.055),
                Colors.white.withValues(alpha: 0.015),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: OcinColors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: OcinColors.amber.withValues(alpha: 0.24),
                  ),
                ),
                child: Icon(icon, size: 17, color: OcinColors.amber),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: OcinColors.ink,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: OcinColors.muted.withValues(alpha: 0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
