import '../models/lesson.dart';

class ChatAnswer {
  final List<String> keywords;
  final String answer;
  final List<LessonSource> sources;
  final String? relatedLessonId;

  const ChatAnswer({
    required this.keywords,
    required this.answer,
    required this.sources,
    this.relatedLessonId,
  });
}

const _nasaSolar = LessonSource(
  label: 'NASA — Solar System',
  url: 'https://science.nasa.gov/solar-system/',
);
const _nasaMoon = LessonSource(
  label: 'NASA — Moon',
  url: 'https://science.nasa.gov/moon/',
);
const _nasaSun = LessonSource(
  label: 'NASA — Sun',
  url: 'https://science.nasa.gov/sun/',
);
const _nasaStars = LessonSource(
  label: 'NASA — Stars',
  url: 'https://science.nasa.gov/universe/stars/',
);
const _nasaBlackHole = LessonSource(
  label: 'NASA — Black Holes',
  url: 'https://science.nasa.gov/universe/black-holes/',
);
const _nasaUniverse = LessonSource(
  label: 'NASA — Universe',
  url: 'https://science.nasa.gov/universe/overview/',
);
const _nasaAstro = LessonSource(
  label: 'NASA — Astrophysics',
  url: 'https://science.nasa.gov/astrophysics/',
);
const _nasaKepler = LessonSource(
  label: 'NASA — Kepler’s Laws',
  url: 'https://science.nasa.gov/solar-system/keplers-laws/',
);

const List<ChatAnswer> _answers = [
  ChatAnswer(
    keywords: ['halo', 'hai', 'siapa kamu', 'terima kasih', 'ocin'],
    answer: 'Halo! Aku Ocin 🐹 Panduan belajarmu di dunia astronomi. Tanya saja tentang tata surya, planet, Bulan, Matahari, bintang, galaksi, nebula, lubang hitam, atau rumus fisika di baliknya.',
    sources: [_nasaSolar],
  ),
  ChatAnswer(
    keywords: ['lubang hitam', 'black hole', 'horizon peristiwa'],
    answer: 'Lubang hitam punya gravitasi begitu kuat sampai cahaya tidak bisa keluar dari horizon peristiwanya. Ada yang bermassa bintang, ada juga lubang hitam supermasif di pusat galaksi.',
    sources: [_nasaBlackHole],
    relatedLessonId: 'black-hole',
  ),
  ChatAnswer(
    keywords: ['big bang', 'alam semesta', 'kosmologi', 'cmb', 'energi gelap'],
    answer: 'Model Big Bang menyatakan alam semesta mengembang dari keadaan sangat panas dan padat sekitar 13,8 miliar tahun lalu. Bukti kuatnya adalah radiasi latar kosmik dan pergeseran merah galaksi.',
    sources: [_nasaUniverse],
    relatedLessonId: 'kosmologi',
  ),
  ChatAnswer(
    keywords: ['galaksi', 'bima sakti', 'andromeda'],
    answer: 'Galaksi adalah kumpulan miliaran bintang, gas, dan materi gelap. Bumi berada di Bima Sakti, galaksi spiral berpalang dengan lubang hitam supermasif Sagittarius A* di pusatnya.',
    sources: [_nasaUniverse],
    relatedLessonId: 'galaksi',
  ),
  ChatAnswer(
    keywords: ['nebula'],
    answer: 'Nebula adalah awan gas dan debu. Warna merah umumnya berasal dari hidrogen, hijau/biru dari oksigen. Banyak nebula menjadi tempat lahirnya bintang baru.',
    sources: [_nasaStars],
    relatedLessonId: 'nebula',
  ),
  ChatAnswer(
    keywords: ['bintang', 'supernova', 'bintang neutron', 'pulsar'],
    answer: 'Bintang lahir dari awan gas yang runtuh karena gravitasi. Bintang kecil seperti Matahari berakhir sebagai katai putih; bintang sangat masif bisa meledak sebagai supernova lalu menjadi bintang neutron atau lubang hitam.',
    sources: [_nasaStars],
    relatedLessonId: 'bintang',
  ),
  ChatAnswer(
    keywords: ['matahari', 'fusi', 'sinar matahari'],
    answer: 'Matahari menghasilkan energi lewat fusi nuklir: inti hidrogen bergabung menjadi helium di suhu sekitar 15 juta °C. Energinya membutuhkan ribuan tahun untuk keluar dari inti, lalu sekitar 500 detik untuk sampai ke Bumi.',
    sources: [_nasaSun],
    relatedLessonId: 'matahari',
  ),
  ChatAnswer(
    keywords: ['bulan', 'fase bulan', 'gerhana', 'pasang surut'],
    answer: 'Bulan bersinar karena memantulkan cahaya Matahari. Fase terjadi saat posisi Bulan terhadap Bumi dan Matahari berubah. Gerhana Bulan berbeda — itu terjadi ketika bayangan Bumi menutupi Bulan.',
    sources: [_nasaMoon],
    relatedLessonId: 'bulan',
  ),
  ChatAnswer(
    keywords: ['tata surya', 'solar system', 'planet', 'pluto'],
    answer: 'Tata surya adalah Matahari beserta semua benda yang mengorbitnya: delapan planet, bulan, asteroid, dan komet. Gravitasi Matahari menguasai hampir 99,8% massa sistem ini.',
    sources: [_nasaSolar],
    relatedLessonId: 'tata-surya',
  ),
  ChatAnswer(
    keywords: ['kecepatan lepas', 'escape velocity'],
    answer: 'Kecepatan lepas dihitung v = √(2GM/R), dengan G konstanta gravitasi, M massa benda, dan R jari-jarinya. Di Bumi nilainya sekitar 11,2 km/s.',
    sources: [_nasaKepler],
  ),
  ChatAnswer(
    keywords: ['kepler', 'periode orbit', 'hukum kepler', 'orbit'],
    answer: 'Hukum Kepler III: kuadrat periode orbit (T²) sebanding dengan pangkat tiga jarak rata-rata (a³). Dipakai untuk menghitung masa orbit planet atau satelit.',
    sources: [_nasaKepler],
  ),
  ChatAnswer(
    keywords: ['gravitasi', 'gaya gravitasi', 'rumus', 'fisika', 'matematika'],
    answer: 'Gaya gravitasi Newton: F = G·m₁·m₂/r². Makin besar massa, makin kuat gayanya; makin jauh jaraknya, gaya turun secara kuadratik.',
    sources: [_nasaKepler],
  ),
  ChatAnswer(
    keywords: ['astrofisika', 'spektroskopi', 'spektrum'],
    answer: 'Astrofisika memakai fisika untuk menjelaskan benda langit. Dengan spektroskopi, cahaya dipecah menjadi spektrum supaya kita bisa mengenali unsur kimia di bintang atau galaksi.',
    sources: [_nasaAstro],
    relatedLessonId: 'astrofisika',
  ),
];

ChatAnswer answerFor(String input) {
  final q = input.toLowerCase();
  for (final answer in _answers) {
    if (answer.keywords.any(q.contains)) return answer;
  }
  return const ChatAnswer(
    keywords: [],
    answer: 'Aku belum punya jawaban untuk itu di materi bawaan. Coba tanya soal tata surya, Bulan, Matahari, bintang, galaksi, lubang hitam, atau rumus fisika — nanti aku sertakan sumbernya juga.',
    sources: [_nasaSolar],
  );
}

const List<String> chatSuggestions = [
  'Apa itu lubang hitam?',
  'Kenapa Bulan berubah fase?',
  'Bagaimana Matahari menghasilkan energi?',
  'Jelaskan Hukum Kepler!',
];
