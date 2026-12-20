import 'package:material_ui/material_ui.dart';

enum Level { pemula, menengah, lanjutan }

extension LevelLabel on Level {
  String get label => switch (this) {
    Level.pemula => 'Pemula',
    Level.menengah => 'Menengah',
    Level.lanjutan => 'Lanjutan',
  };

  Color get color => switch (this) {
    Level.pemula => const Color(0xFF8ED9C5),
    Level.menengah => const Color(0xFFFFD166),
    Level.lanjutan => const Color(0xFFFF9C8E),
  };
}

class LessonSource {
  final String label;
  final String url;

  const LessonSource({required this.label, required this.url});
}

class LessonSection {
  final String heading;
  final String body;
  final String? tip;

  /// Sumber tambahan khusus untuk bagian yang lebih mendalam.
  final List<LessonSource> sources;

  const LessonSection({
    required this.heading,
    required this.body,
    this.tip,
    this.sources = const <LessonSource>[],
  });
}

class Lesson {
  final String id;
  final String title;

  /// Satu materi bisa masuk beberapa kategori, sehingga semua topik bisa
  /// dijangka tanpa menambah judul materi baru.
  final List<String> categories;
  final String emoji;
  final String summary;
  final Level level;
  final int minutes;
  final bool premium;
  final List<LessonSection> sections;
  final List<String> facts;
  final List<LessonSource> sources;
  final Color colorA;
  final Color colorB;

  const Lesson({
    required this.id,
    required this.title,
    required this.categories,
    required this.emoji,
    required this.summary,
    required this.level,
    required this.minutes,
    this.premium = false,
    required this.sections,
    required this.facts,
    required this.sources,
    required this.colorA,
    required this.colorB,
  });

  /// Kategori utama untuk label kartu.
  String get category => categories.first;
}
