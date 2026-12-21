import '../models/lesson.dart';

class SkyEvent {
  final String emoji;
  final String title;
  final String when;
  final String body;
  final String imageAsset;
  final LessonSource source;

  const SkyEvent({
    required this.emoji,
    required this.title,
    required this.when,
    required this.body,
    required this.imageAsset,
    required this.source,
  });
}

/// Fenomena langit yang bisa dipantau tanpa peralatan khusus.
const List<SkyEvent> skyEvents = [
  SkyEvent(
    emoji: '☄️',
    title: 'Hujan Meteor Geminid',
    when: '13–14 Desember tiap tahun',
    body:
        'Hingga ~100 meteor per jam bisa terlihat di langit gelap. '
        'Debunya berasal dari asteroid 3200 Phaethon.',
    imageAsset: 'assets/images/sky_geminid.jpg',
    source: LessonSource(
      label: 'NASA — Meteor Showers',
      url: 'https://science.nasa.gov/meteor-showers/',
    ),
  ),
  SkyEvent(
    emoji: '🌕',
    title: 'Supermoon',
    when: 'Beberapa kali setahun',
    body:
        'Bulan purnama yang dekat dengan Bumi tampak ~14% lebih besar '
        'dan ~30% lebih terang daripada biasanya.',
    imageAsset: 'assets/images/sky_supermoon.jpg',
    source: LessonSource(
      label: 'NASA — Moon',
      url: 'https://science.nasa.gov/moon/',
    ),
  ),
  SkyEvent(
    emoji: '🌌',
    title: 'Aurora',
    when: 'Di lintang tinggi, saat Matahari aktif',
    body:
        'Partikel Matahari menabrak oksigen dan nitrogen di atmosfer, '
        'menghasilkan tirai cahaya hijau, merah, atau ungu.',
    imageAsset: 'assets/images/sky_aurora.jpg',
    source: LessonSource(
      label: 'NASA — Sun',
      url: 'https://science.nasa.gov/sun/',
    ),
  ),
  SkyEvent(
    emoji: '🌘',
    title: 'Gerhana Bulan',
    when: '2–5 kali setahun',
    body:
        'Bumi menghalangi cahaya Matahari ke Bulan. Atmosfer Bumi '
        'membiasakan cahaya merah, sehingga Bulan tampak tembaga.',
    imageAsset: 'assets/images/sky_eclipse.jpg',
    source: LessonSource(
      label: 'NASA — Eclipses',
      url: 'https://science.nasa.gov/eclipses/',
    ),
  ),
];
