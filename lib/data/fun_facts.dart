import '../models/lesson.dart';

class FunFact {
  final String emoji;
  final String title;
  final String body;
  final LessonSource source;

  const FunFact({
    required this.emoji,
    required this.title,
    required this.body,
    required this.source,
  });
}

/// Fakta astronomi yang singkat, padat, dan bersumber.
const List<FunFact> funFacts = [
  FunFact(
    emoji: '🌕',
    title: 'Bulan selalu menampilkan wajah yang sama',
    body:
        'Bulan berputar sekali setiap mengorbit Bumi, sehingga kita hampir '
        'selalu melihat sisi yang sama. Sisi jauhnya baru dipetakan tahun 1959.',
    source: LessonSource(
      label: 'NASA — Moon',
      url: 'https://science.nasa.gov/moon/',
    ),
  ),
  FunFact(
    emoji: '🌌',
    title: 'Bima Sakti punya jantung yang sangat berat',
    body:
        'Di pusat galaksi kita ada Sagittarius A*, lubang hitam bermassa '
        'sekitar 4 juta kali Matahari. Bintang di dekatnya melaju ribuan km/s.',
    source: LessonSource(
      label: 'NASA — Black Holes',
      url: 'https://science.nasa.gov/universe/black-holes/',
    ),
  ),
  FunFact(
    emoji: '💫',
    title: 'Bintang bisa jadi penggaris kosmik',
    body:
        'Bintang Cepheid meredup dan menyala secara teratur. Periodenya '
        'dipakai astronom untuk mengukur jarak galaksi jauh.',
    source: LessonSource(
      label: 'NASA — Stars',
      url: 'https://science.nasa.gov/universe/stars/',
    ),
  ),
  FunFact(
    emoji: '🪨',
    title: 'Asteroid membawa bahan kehidupan',
    body:
        'Sampel asteroid Bennu yang pulang tahun 2023 mengandung senyawa '
        'karbon dan fosfat — bahan dasar kehidupan.',
    source: LessonSource(
      label: 'NASA — OSIRIS-REx',
      url: 'https://science.nasa.gov/mission/osiris-rex/',
    ),
  ),
  FunFact(
    emoji: '🪐',
    title: 'Cincin bukan milik Saturnus saja',
    body:
        'Jupiter, Uranus, dan Neptunus juga punya cincin. Cincinnya lebih '
        'tipis, gelap, dan sulit terlihat dari Bumi.',
    source: LessonSource(
      label: 'NASA — Solar System',
      url: 'https://science.nasa.gov/solar-system/',
    ),
  ),
];
