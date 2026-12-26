import 'package:material_ui/material_ui.dart';

import '../theme/ocin_theme.dart';

/// Bar navigasi bawah bergaya "dock mainan": ikon bulat, warna hangat,
/// dan gelembung aktif yang lembut saat dipilih.
class CuteBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const CuteBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  static const _items = [
    _NavItem(
      id: 'home',
      label: 'Beranda',
      icon: Icons.home_rounded,
      color: OcinColors.amber,
    ),
    _NavItem(
      id: 'learn',
      label: 'Learn',
      icon: Icons.menu_book_rounded,
      color: OcinColors.peach,
    ),
    _NavItem(
      id: 'explore',
      label: 'Eksplore',
      icon: Icons.travel_explore_rounded,
      color: Color(0xFF7C9EE0),
    ),
    _NavItem(
      id: 'account',
      label: 'Account',
      icon: Icons.person_rounded,
      color: Color(0xFFC7A6F5),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x88000000),
                blurRadius: 26,
                offset: Offset(0, 12),
              ),
              BoxShadow(
                color: Color(0x22F2C879),
                blurRadius: 22,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xF22A3344), Color(0xF2141C28)],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 26,
                  right: 26,
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 7,
                  ),
                  child: Row(
                    children: List.generate(_items.length, (index) {
                      final item = _items[index];
                      return Expanded(
                        child: _NavButton(
                          item: item,
                          selected: currentIndex == index,
                          onTap: () => onSelect(index),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String id;
  final String label;
  final IconData icon;
  final Color color;

  const _NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = item.color;
    return GestureDetector(
      key: Key('nav-${item.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.95,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.30),
                      color.withValues(alpha: 0.08),
                    ],
                  )
                : null,
            color: selected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? color.withValues(alpha: 0.52)
                  : Colors.transparent,
              width: 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.22),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 32,
                height: 27,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.12 : 1.0,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        item.icon,
                        size: 22,
                        color: selected
                            ? color
                            : OcinColors.muted.withValues(alpha: 0.72),
                      ),
                    ),
                    if (selected)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 10,
                          color: color.withValues(alpha: 0.95),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 10,
                  height: 1.15,
                  letterSpacing: 0.2,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? color
                      : OcinColors.muted.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
