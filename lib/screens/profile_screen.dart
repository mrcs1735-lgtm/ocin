import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/badge.dart';
import '../screens/auth_screen.dart';
import '../services/account_service.dart';
import '../services/gamification_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/common.dart';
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
            Align(
              alignment: Alignment.centerLeft,
              child: SidebarMenuButton(
                key: const Key('open-sidebar-account'),
                onTap: onOpenMenu,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [OcinColors.navy, OcinColors.navySoft],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(child: StarField()),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _pickPhoto(context),
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: OcinColors.surface,
                              backgroundImage: prefs.profilePhotoPath != null
                                  ? FileImage(File(prefs.profilePhotoPath!))
                                  : null,
                              child: prefs.profilePhotoPath == null
                                  ? const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 38,
                                    )
                                  : null,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: OcinColors.indigo,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: OcinColors.navy,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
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
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isPremium ? 'Premium member' : 'Akun gratis',
                              style: const TextStyle(
                                color: OcinColors.lilac,
                                fontSize: 12.5,
                              ),
                            ),
                            if (prefs.profilePhotoPath != null)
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
                                    fontSize: 11,
                                    color: OcinColors.muted,
                                  ),
                                ),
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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OcinColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: OcinColors.line),
              ),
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
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Badge pencapaian',
                style: Theme.of(context).textTheme.titleLarge,
              ),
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
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: OcinColors.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Text('💎', style: TextStyle(fontSize: 30)),
                    const SizedBox(height: 8),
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
              'Dibuat dengan 🐹 untuk para penjelajah langit.',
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OcinColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: OcinColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tier.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(tier.icon, color: tier.color, size: 23),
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
                      style: const TextStyle(
                        fontSize: 11,
                        color: OcinColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: GamificationService.progressToNext(xp),
              minHeight: 7,
              backgroundColor: OcinColors.line,
              valueColor: AlwaysStoppedAnimation<Color>(tier.color),
            ),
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
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: unlocked
            ? badge.color.withValues(alpha: 0.14)
            : OcinColors.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? badge.color.withValues(alpha: 0.6)
              : OcinColors.line,
        ),
      ),
      child: Row(
        children: [
          Icon(
            badge.icon,
            color: unlocked ? badge.color : OcinColors.muted,
            size: 21,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: unlocked ? OcinColors.ink : OcinColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unlocked ? badge.description : 'Terkunci',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: OcinColors.muted,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OcinColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: OcinColors.indigo, size: 20),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: OcinColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: OcinColors.muted),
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
            color: OcinColors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: OcinColors.lilac.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: OcinColors.indigo, size: 20),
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
