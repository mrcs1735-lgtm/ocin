import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../screens/auth_screen.dart';
import '../services/account_service.dart';
import '../services/preferences_service.dart';
import '../theme/ocin_theme.dart';
import '../widgets/name_dialog.dart';

/// Halaman Pengaturan: ukuran teks, sapaan, chat & premium, data, dan info.
class SettingsScreen extends StatefulWidget {
  final PreferencesService prefs;
  final AccountService accounts;
  final Future<void> Function(double value) onTextScaleChanged;
  final VoidCallback onNameChanged;
  final VoidCallback onPremiumChanged;
  final VoidCallback onAccountChanged;
  final Future<void> Function() onReset;

  const SettingsScreen({
    super.key,
    required this.prefs,
    required this.accounts,
    required this.onTextScaleChanged,
    required this.onNameChanged,
    required this.onPremiumChanged,
    required this.onAccountChanged,
    required this.onReset,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _scale = widget.prefs.textScale;

  PreferencesService get _prefs => widget.prefs;

  void _setScale(double value) {
    setState(() => _scale = value);
    unawaited(widget.onTextScaleChanged(value));
  }

  Future<void> _editName() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(initialName: _prefs.savedUserName ?? ''),
    );
    if (name == null) return;

    await _prefs.setUserName(name);
    if (!mounted) return;

    widget.onNameChanged();
    setState(() {});
    final saved = _prefs.savedUserName;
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

  Future<void> _openAuth({required bool register}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AuthScreen(accounts: widget.accounts, initialRegister: register),
      ),
    );
    if (changed == true && mounted) widget.onAccountChanged();
  }

  Future<void> _editAccountName() async {
    final account = widget.accounts.account;
    if (account == null) return;
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(initialName: account.name),
    );
    if (name == null) return;
    try {
      await widget.accounts.updateName(name);
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;
    widget.onAccountChanged();
    setState(() {});
  }

  Future<void> _signOut() async {
    await widget.accounts.signOut();
    if (!mounted) return;
    widget.onAccountChanged();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sudah keluar. Data belajar tetap di perangkat ini.'),
      ),
    );
  }

  Future<void> _resetChatQuota() async {
    await _prefs.resetChatQuota();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _prefs.isPremium
              ? 'Premium aktif — chat tetap tanpa batas.'
              : 'Kuota diatur ulang — ${PreferencesService.freeDailyChatLimit} '
                    'chat gratis tersedia lagi hari ini.',
        ),
      ),
    );
  }

  Future<void> _setPremium(bool value) async {
    await _prefs.setPremium(value);
    if (!mounted) return;
    widget.onPremiumChanged();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Semua fitur premium sudah terbuka.'
              : 'Kembali ke mode gratis.',
        ),
      ),
    );
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: OcinColors.surface,
        title: const Text('Reset data demo?'),
        content: const Text(
          'Nama sapaan, progres materi, kuota chat, status premium, dan '
          'ukuran teks akan dikembalikan ke awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await widget.onReset();
    if (!mounted) return;
    setState(() => _scale = _prefs.textScale);
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Ocin',
      applicationVersion: '1.0.0',
      applicationLegalese: 'Belajar astronomi jadi menyenangkan.',
      children: const [
        SizedBox(height: 12),
        Text(
          'Ocin menggabungkan teks, ilustrasi, animasi, dan interaksi untuk '
          'membuat astronomi mudah dipahami, mulai dari pemula hingga '
          'tingkat lanjut.',
        ),
      ],
    );
  }

  void _showSources() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: OcinColors.surface,
        title: const Text('Sumber & kredit'),
        content: const SingleChildScrollView(
          child: Text(
            'Seluruh materi dan jawaban Ocin disusun dengan mengacu pada '
            'sumber ilmiah tepercaya seperti NASA, ESA, ESO, Encyclopaedia '
            'Britannica, dan Particle Data Group. Tautan sumber tersedia di '
            'setiap materi, jawaban chat, dan rumus.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = _prefs.isPremium;
    final remaining = _prefs.remainingChats;
    final account = widget.accounts.account;
    final percent = (_scale * 100).round();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const _SectionTitle('Akun'),
          _SettingTile(
            icon: account == null
                ? Icons.person_add_outlined
                : Icons.account_circle_outlined,
            title: account == null ? 'Buat akun Ocin' : account.name,
            subtitle: account == null
                ? 'Simpan progres dan sapaan di perangkat ini.'
                : account.email,
            trailing: account == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _editAccountName,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        tooltip: 'Ubah nama akun',
                      ),
                      IconButton(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout, size: 18),
                        tooltip: 'Keluar',
                      ),
                    ],
                  ),
            onTap: account == null ? () => _openAuth(register: true) : null,
          ),
          if (account == null)
            _SettingTile(
              icon: Icons.login,
              title: 'Masuk ke akun',
              subtitle: 'Lanjutkan akun yang sudah dibuat.',
              onTap: () => _openAuth(register: false),
            ),
          const _SectionTitle('Tampilan'),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            decoration: BoxDecoration(
              color: OcinColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _IconBadge(icon: Icons.format_size),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ukuran teks',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: OcinColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Berlaku di seluruh halaman aplikasi.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: OcinColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: OcinColors.mint,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _scale,
                  min: 0.9,
                  max: 1.2,
                  divisions: 6,
                  label: '$percent%',
                  onChanged: _setScale,
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: OcinColors.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: OcinColors.line),
                  ),
                  child: const Text(
                    'Contoh: Ocin siap menemani belajar astronomi.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: OcinColors.ink,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _scale == 1.0 ? null : () => _setScale(1.0),
                    icon: const Icon(Icons.restart_alt, size: 16),
                    label: const Text('Kembalikan normal'),
                  ),
                ),
              ],
            ),
          ),
          const _SectionTitle('Sapaan'),
          _SettingTile(
            icon: Icons.badge_outlined,
            title: 'Nama sapaan',
            subtitle: _prefs.savedUserName == null
                ? 'Belum diatur — sapaan memakai "teman"'
                : 'Sapaan beranda: Halo, ${_prefs.savedUserName}!',
            onTap: _editName,
          ),
          const _SectionTitle('Chat & Premium'),
          _SettingTile(
            icon: Icons.workspace_premium,
            title: 'Akses premium (demo)',
            subtitle: isPremium
                ? 'Semua fitur premium terbuka.'
                : 'Aktifkan untuk mencoba semua fitur premium.',
            trailing: Switch(value: isPremium, onChanged: _setPremium),
          ),
          _SettingTile(
            icon: Icons.restart_alt,
            title: 'Atur ulang kuota chat',
            subtitle: isPremium
                ? 'Premium aktif — chat tanpa batas.'
                : 'Sisa $remaining dari '
                      '${PreferencesService.freeDailyChatLimit} chat gratis hari ini.',
            onTap: _resetChatQuota,
          ),
          const _SectionTitle('Data'),
          _SettingTile(
            icon: Icons.delete_sweep_outlined,
            iconColor: OcinColors.peach,
            title: 'Reset data demo',
            subtitle: 'Hapus progres, nama sapaan, dan status premium.',
            onTap: _confirmReset,
          ),
          const _SectionTitle('Tentang'),
          _SettingTile(
            icon: Icons.science_outlined,
            title: 'Tentang Ocin',
            subtitle: 'Versi 1.0.0',
            onTap: _showAbout,
          ),
          _SettingTile(
            icon: Icons.verified_outlined,
            title: 'Sumber & kredit',
            subtitle: 'NASA, ESA, ESO, dan lembaga ilmiah lainnya.',
            onTap: _showSources,
          ),
          const SizedBox(height: 18),
          const Text(
            'Dibuat dengan 🐹 untuk para penjelajah langit.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: OcinColors.muted),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: OcinColors.muted,
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconBadge({required this.icon, this.color = OcinColors.indigo});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor = OcinColors.indigo,
    this.trailing,
    this.onTap,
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
              _IconBadge(icon: icon, color: iconColor),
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
              trailing ??
                  const Icon(Icons.chevron_right, color: OcinColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
