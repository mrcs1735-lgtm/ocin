import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/badge.dart';
import '../screens/auth_screen.dart';
import '../services/account_service.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/observatory.dart';
import '../widgets/ocin_sidebar.dart';
import '../widgets/name_dialog.dart';

class ProfileScreen extends StatelessWidget {
  final PreferencesService prefs;
  final AccountService accounts;
  final VoidCallback onOpenMenu;
  final VoidCallback onPremium;
  final VoidCallback onReset;
  final VoidCallback onNameChanged;
  final VoidCallback onAccountChanged;
  final VoidCallback onOpenSettings;

  const ProfileScreen({
    super.key,
    required this.prefs,
    required this.accounts,
    required this.onOpenMenu,
    required this.onPremium,
    required this.onReset,
    required this.onNameChanged,
    required this.onAccountChanged,
    required this.onOpenSettings,
  });

  Future<void> _pickPhoto(BuildContext context) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    await prefs.setProfilePhotoPath(picked.path);
    if (!context.mounted) return;
    onNameChanged();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Foto profil diperbarui.')));
  }

  Future<void> _removePhoto(BuildContext context) async {
    await prefs.setProfilePhotoPath(null);
    if (!context.mounted) return;
    onNameChanged();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Foto profil dihapus.')));
  }

  Future<void> _editName(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(initialName: prefs.savedUserName ?? ''),
    );
    if (name == null) return;

    await prefs.setUserName(name);
    if (!context.mounted) return;

    onNameChanged();
    final saved = prefs.savedUserName;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved == null
              ? 'Nama dihapus. Sapaan kembali memakai "teman".'
              : 'Sapaan diperbarui: Halo, $saved!',
        ),
      ),
    );
  }

  Future<void> _openAuth(BuildContext context, {required bool register}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AuthScreen(accounts: accounts, initialRegister: register),
      ),
    );
    if (changed == true && context.mounted) onAccountChanged();
  }

  Future<void> _editAccountName(BuildContext context) async {
    final account = accounts.account;
    if (account == null) return;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(initialName: account.name),
    );
    if (name == null) return;

    try {
      await accounts.updateName(name);
    } on AuthException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!context.mounted) return;
    onAccountChanged();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Nama akun diperbarui.')));
  }

  Future<void> _signOut(BuildContext context) async {
    await accounts.signOut();
    if (!context.mounted) return;
    onAccountChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sudah keluar. Data belajar tetap di perangkat ini.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = prefs.isPremium;
    final remaining = prefs.remainingChats;
    final account = accounts.account;
    final unlockedIds = GamificationService.unlockedIds(prefs);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          children: [
            ObservatoryHeader(
              leading: SidebarMenuButton(
                key: const Key('open-sidebar-account'),
                onTap: onOpenMenu,
              ),
              kicker: 'JENDELA 03 · KABIN HANGAT',
              title: 'Account',
              subtitle: 'Catatan perjalananmu bersama Ocin.',
              mood: SkyMood.warm,
            ),
            const SizedBox(height: 14),
            const OcinGuide(
              message: 'Profil, level, dan stiker pencapaianmu tersimpan rapi di jurnal ini.',
              icon: Icons.person_rounded,
              accent: OcinColors.peach,
            ),
            const SizedBox(height: 20),
            GlassPanel(
              blur: true,
              radius: 26,
              tint: OcinColors.amber,
              borderColor: OcinColors.amber.withValues(alpha: 0.32),
              hudCorners: true,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HudLabel(
                    'PILOT PROFILE · KABIN 03',
                    color: OcinColors.amber,
                    fontSize: 8.8,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _pickPhoto(context),
                        child: GlowRing(
                          progress: GamificationService.progressToNext(
                            prefs.quizXp,
                          ),
                          size: 86,
                          strokeWidth: 4,
                          color: OcinColors.amber,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 35,
                                backgroundColor: OcinColors.surface,
                                backgroundImage: prefs.profilePhotoPath != null
                                    ? FileImage(File(prefs.profilePhotoPath!))
                                    : null,
                                child: prefs.profilePhotoPath == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        color: Colors.white,
                                        size: 34,
                                      )
                                    : null,
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: OcinColors.amber,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: OcinColors.navy,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 12,
                                    color: OcinColors.navy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prefs.savedUserName ?? 'Teman Ocin',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                color: OcinColors.ink,
                                fontSize: 21,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isPremium ? 'Premium member' : 'Akun gratis',
                              style: const TextStyle(
                                color: OcinColors.lilac,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.bolt_rounded,
                                        size: 13,
                                        color: OcinColors.amber,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${prefs.quizXp} XP',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: OcinColors.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (prefs.profilePhotoPath != null) ...[
                                  const SizedBox(width: 6),
                                  TextButton(
                                    onPressed: () => _removePhoto(context),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 28),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Hapus foto',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: OcinColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _LevelCard(prefs: prefs),
            const SizedBox(height: 18),
            GlassPanel(
              radius: 22,
              padding: const EdgeInsets.all(16),
              tint: OcinColors.mint,
              borderColor: OcinColors.mint.withValues(alpha: 0.24),
              child: account == null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.person_add_outlined,
                              color: OcinColors.lilac,
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Akun Ocin',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: OcinColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Buat akun agar progres dan sapaan tersinkron '
                          'di perangkat ini. Bisa dipindah ke cloud nanti.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: OcinColors.muted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: () =>
                                    _openAuth(context, register: true),
                                child: const Text('Buat akun'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _openAuth(context, register: false),
                                child: const Text('Masuk'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.verified,
                              color: OcinColors.mint,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                account.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: OcinColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          account.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: OcinColors.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => _editAccountName(context),
                              child: const Text('Ubah nama'),
                            ),
                            TextButton(
                              onPressed: () => _signOut(context),
                              child: const Text('Keluar'),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.chat_bubble_outline,
                    label: 'Chat hari ini',
                    value: isPremium ? '∞' : '$remaining',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.menu_book_outlined,
                    label: 'Materi selesai',
                    value: '${prefs.completedLessonCount}/10',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.quiz_outlined,
                    label: 'Kuis selesai',
                    value: '${prefs.quizCompletedCount}/10',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.stars_rounded,
                    label: 'XP kuis',
                    value: '${prefs.quizXp}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.whatshot,
                    label: 'Streak',
                    value: '${prefs.quizStreak}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Badge pencapaian',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                HudLabel(
                  '${unlockedIds.length}/${GamificationService.badges.length} STIKER',
                  color: OcinColors.lilac,
                  fontSize: 8.5,
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.6,
              ),
              itemCount: GamificationService.badges.length,
              itemBuilder: (context, index) {
                final badge = GamificationService.badges[index];
                return _BadgeTile(
                  badge: badge,
                  unlocked: unlockedIds.contains(badge.id),
                );
              },
            ),
            const SizedBox(height: 20),
            if (!isPremium)
              GlassPanel(
                radius: 22,
                padding: const EdgeInsets.all(18),
                tint: OcinColors.amber,
                borderColor: OcinColors.amber.withValues(alpha: 0.4),
                hudCorners: true,
                child: Column(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: OcinColors.amber.withValues(alpha: 0.16),
                        border: Border.all(
                          color: OcinColors.amber.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Icon(
                        Icons.diamond_outlined,
                        color: OcinColors.amber,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const HudLabel(
                      'OCIN PREMIUM',
                      color: OcinColors.amber,
                      fontSize: 9.5,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upgrade ke Ocin Premium',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Chat tanpa batas, akses materi lanjutan, dan rumus '
                      'Physics & Math lengkap.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, height: 1.45),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: onPremium,
                      child: const Text('Lihat paket'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            _MenuTile(
              icon: Icons.badge_outlined,
              title: 'Nama sapaan',
              subtitle: prefs.savedUserName == null
                  ? 'Belum diatur — sapaan memakai "teman"'
                  : 'Sapaan di beranda: Halo, ${prefs.savedUserName}!',
              onTap: () => _editName(context),
            ),
            _MenuTile(
              icon: Icons.tune,
              title: 'Pengaturan',
              subtitle: 'Ukuran teks, sapaan, kuota chat, dan data',
              onTap: onOpenSettings,
            ),
            _MenuTile(
              icon: Icons.science_outlined,
              title: 'Tentang Ocin',
              subtitle: 'Edukasi astronomi untuk semua kalangan',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Ocin',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Belajar astronomi jadi menyenangkan.',
                children: const [
                  SizedBox(height: 12),
                  Text(
                    'Ocin menggabungkan teks, ilustrasi, animasi, dan interaksi '
                    'untuk membuat astronomi mudah dipahami, mulai dari '
                    'pemula hingga tingkat lanjut.',
                  ),
                ],
              ),
            ),
            _MenuTile(
              icon: Icons.verified_outlined,
              title: 'Sumber & kredit',
              subtitle: 'NASA, ESA, ESO, dan lembaga ilmiah lainnya',
              onTap: () => showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sumber & kredit'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Seluruh materi dan jawaban Ocin disusun dengan '
                      'mengacu pada sumber ilmiah tepercaya seperti NASA, '
                      'ESA, ESO, Encyclopaedia Britannica, dan Particle Data '
                      'Group. Tautan sumber tersedia di setiap materi, '
                      'jawaban chat, dan rumus.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ),
            ),
            _MenuTile(
              icon: Icons.restart_alt,
              title: 'Reset data demo',
              subtitle: 'Kembali ke paket gratis dan kuota awal',
              onTap: onReset,
            ),
            const SizedBox(height: 16),
            const Text(
              'Dibuat untuk para penjelajah langit bersama Ocin.',
              style: TextStyle(fontSize: 11, color: OcinColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final PreferencesService prefs;

  const _LevelCard({required this.prefs});

  @override
  Widget build(BuildContext context) {
    final xp = prefs.quizXp;
    final level = GamificationService.levelForXp(xp);
    final tier = GamificationService.tierForXp(xp);
    final next = GamificationService.nextTier(xp);
    final toNext = GamificationService.xpToNext(xp);
    final progress = GamificationService.progressToNext(xp);

    return GlassPanel(
      radius: 22,
      padding: const EdgeInsets.all(16),
      tint: tier.color,
      borderColor: tier.color.withValues(alpha: 0.3),
      hudCorners: true,
      child: Row(
        children: [
          GlowRing(
            progress: progress,
            size: 58,
            strokeWidth: 5,
            color: tier.color,
            child: Icon(tier.icon, color: tier.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LEVEL $level · ${tier.title}',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: OcinColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  next == null
                      ? '$xp XP · level maksimum'
                      : '$xp XP · $toNext XP lagi menuju level ${level + 1}',
                  style: const TextStyle(fontSize: 11, color: OcinColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          HudLabel(
            '${(progress * 100).round()}%',
            color: tier.color,
            fontSize: 9.5,
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final OcinBadge badge;
  final bool unlocked;

  const _BadgeTile({required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    final iconColor = unlocked
        ? badge.color
        : OcinColors.paperMuted.withValues(alpha: 0.55);
    final titleColor = unlocked
        ? OcinColors.paperInk
        : OcinColors.paperMuted.withValues(alpha: 0.65);
    final descColor = unlocked
        ? OcinColors.paperMuted
        : OcinColors.paperMuted.withValues(alpha: 0.45);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: unlocked
            ? Color.alphaBlend(
                badge.color.withValues(alpha: 0.13),
                const Color(0xFF262119),
              )
            : const Color(0xCC181E27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? badge.color.withValues(alpha: 0.62)
              : OcinColors.paperLine.withValues(alpha: 0.7),
        ),
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: badge.color.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.14),
              border: Border.all(color: iconColor.withValues(alpha: 0.4)),
            ),
            child: Icon(badge.icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? badge.description : 'Terkunci',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    height: 1.15,
                    color: descColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xE61D2735), Color(0xCC121A25)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: OcinColors.amber, size: 18),
              const Spacer(),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: OcinColors.amber.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: OcinColors.ink,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: OcinColors.muted),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: OcinColors.surface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: OcinColors.amber.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: OcinColors.amber.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(icon, color: OcinColors.amber, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: OcinColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: OcinColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: OcinColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
