import 'package:material_ui/material_ui.dart';

enum MascotMood { happy, thinking, wink }

/// Maskot resmi Ocin — hamster Winter White dari ilustrasi khusus.
/// Gambar disimpan sebagai aset agar bisa diganti tanpa mengubah kode UI.
class HamsterMascot extends StatelessWidget {
  final double size;
  final MascotMood mood;

  const HamsterMascot({
    super.key,
    this.size = 96,
    this.mood = MascotMood.happy,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/ocin_mascot.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: switch (mood) {
        MascotMood.happy => 'Ocin, hamster panduan belajar astronomi',
        MascotMood.thinking => 'Ocin sedang berpikir',
        MascotMood.wink => 'Ocin yang ramah',
      },
    );
  }
}
