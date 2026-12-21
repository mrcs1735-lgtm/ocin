import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';

const _nasaSolar = LessonSource(
  label: 'NASA — Solar System',
  url: 'https://science.nasa.gov/solar-system/',
);
const _nasaPlanets = LessonSource(
  label: 'NASA — Planets',
  url: 'https://science.nasa.gov/planets/',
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
const _nasaUniverse = LessonSource(
  label: 'NASA — Universe',
  url: 'https://science.nasa.gov/universe/',
);
const _nasaBlackHoles = LessonSource(
  label: 'NASA — Black Holes',
  url: 'https://science.nasa.gov/universe/black-holes/',
);
const _nasaExoplanets = LessonSource(
  label: 'NASA — Exoplanets',
  url: 'https://science.nasa.gov/exoplanets/',
);
const _nasaAstro = LessonSource(
  label: 'NASA — Astrophysics',
  url: 'https://science.nasa.gov/astrophysics/',
);
const _nasaEclipses = LessonSource(
  label: 'NASA — Eclipses',
  url: 'https://science.nasa.gov/eclipses/',
);
const _nasaSky = LessonSource(
  label: 'NASA — Night Sky',
  url: 'https://science.nasa.gov/skywatching/',
);
const _nasaSmallBodies = LessonSource(
  label: 'NASA — Asteroids, Comets & Meteors',
  url: 'https://science.nasa.gov/solar-system/asteroids-comets-meteors/',
);
const _nasaTelescope = LessonSource(
  label: 'NASA — Telescopes',
  url: 'https://science.nasa.gov/universe/telescopes/',
);
const _nasaWebb = LessonSource(
  label: 'NASA — James Webb Space Telescope',
  url: 'https://science.nasa.gov/mission/webb/',
);
const _esa = LessonSource(
  label: 'ESA — Space Science',
  url: 'https://www.esa.int/Science_Exploration/Space_Science',
);
const _iau = LessonSource(
  label: 'IAU — International Astronomical Union',
  url: 'https://www.iau.org/public/themes/constellations/',
);
const _britannica = LessonSource(
  label: 'Encyclopaedia Britannica — Astronomy',
  url: 'https://www.britannica.com/science/astronomy',
);
const _eso = LessonSource(
  label: 'ESO — Telescopes and Instruments',
  url: 'https://www.eso.org/public/teles-instr/',
);

LessonSection _s(String h, String b, {String? tip}) =>
    LessonSection(heading: h, body: b, tip: tip);

final List<Lesson> lessons = [
  // ===================== ASTRION (Pemula) =====================
  Lesson(
    id: 'astrion-astronomi',
    title: 'Apa Itu Astronomi',
    categories: ['Astrion'],
    emoji: '🔭',
    summary:
        'Pintu masuk memahami ilmu yang mempelajari langit dan alam semesta.',
    level: Level.pemula,
    minutes: 5,
    sections: [
      _s(
        'Definisi astronomi',
        'Astronomi adalah ilmu yang mempelajari benda langit dan fenomena di luar atmosfer Bumi, seperti bintang, planet, galaksi, nebula, hingga alam semesta secara keseluruhan. Astronomi memakai pengamatan, fisika, matematika, dan data untuk menjelaskan apa yang terjadi di langit.',
      ),
      _s(
        'Apa yang dipelajari?',
        'Astronom mempelajari posisi, gerak, komposisi, suhu, jarak, dan evolusi benda langit. Dari pertanyaan sederhana seperti "mengapa Bulan berubah bentuk?" sampai "bagaimana alam semesta bermula?" semuanya masuk wilayah astronomi.',
        tip: 'Astronomi berbeda dari astrologi. Astronomi adalah sains berbasis bukti dan pengamatan.',
      ),
      _s(
        'Mengapa penting?',
        'Astronomi membantu manusia memahami waktu, navigasi, musim, dan tempat Bumi di alam semesta. Teknologi seperti kamera digital, GPS, dan teknik pencitraan medis juga berkembang dari kebutuhan pengamatan astronomi.',
      ),
    ],
    facts: [
      'Astronomi adalah salah satu ilmu tertua yang dipelajari manusia.',
      'Observatorium modern mengamati langit bukan hanya dengan cahaya tampak, tetapi juga radio, inframerah, dan sinar-X.',
    ],
    sources: [_nasaUniverse, _britannica],
    colorA: Color(0xFF5B6CFF),
    colorB: Color(0xFF8EA0FF),
  ),
  Lesson(
    id: 'astrion-bola-langit',
    title: 'Bola Langit dan Konstelasi',
    categories: ['Astrion'],
    emoji: '🌌',
    summary: 'Cara manusia memetakan langit dengan pola bintang.',
    level: Level.pemula,
    minutes: 6,
    sections: [
      _s(
        'Bola langit',
        'Bola langit adalah bola khayal raksasa yang mengelilingi Bumi. Meskipun bintang berada pada jarak yang berbeda-beda, kita membayangkannya menempel pada bola ini agar mudah memetakan posisi benda langit.',
      ),
      _s(
        'Konstelasi',
        'Konstelasi adalah pola bintang yang diberi nama dan batas wilayah resmi di langit. IAU menetapkan 88 konstelasi modern, seperti Orion, Ursa Major, dan Crux. Konstelasi membantu manusia mengenali arah dan musim.',
        tip: 'Bintang dalam satu konstelasi biasanya tidak berdekatan di ruang nyata; mereka hanya tampak berdekatan dari Bumi.',
      ),
      _s(
        'Asterisma dan bintang terang',
        'Asterisma adalah pola bintang yang populer tetapi bukan konstelasi resmi, misalnya Biduk/Big Dipper. Bintang terang seperti Sirius, Vega, dan Polaris sering dipakai sebagai penunjuk arah.',
      ),
    ],
    facts: [
      'Ada 88 konstelasi resmi yang diakui IAU.',
      'Polaris berada dekat kutub langit utara sehingga tampak hampir tidak bergeser.',
    ],
    sources: [_iau, _nasaSky],
    colorA: Color(0xFF3D5CFF),
    colorB: Color(0xFF7A8CFF),
  ),
  Lesson(
    id: 'astrion-matahari-bulan-bumi',
    title: 'Matahari, Bulan, dan Bumi',
    categories: ['Astrion'],
    emoji: '🌍',
    summary: 'Tiga benda langit yang paling memengaruhi kehidupan kita.',
    level: Level.pemula,
    minutes: 6,
    sections: [
      _s(
        'Bumi',
        'Bumi adalah planet tempat kita tinggal. Bumi berotasi (berputar pada porosnya) setiap sekitar 24 jam sehingga terjadi siang dan malam, dan berevolusi mengelilingi Matahari selama sekitar 365 hari.',
      ),
      _s(
        'Matahari',
        'Matahari adalah bintang pusat tata surya. Cahayanya memberi energi bagi kehidupan, menghangatkan Bumi, dan memengaruhi iklim. Gravitasi Matahari juga menjaga planet-planet tetap mengorbit.',
      ),
      _s(
        'Bulan',
        'Bulan adalah satelit alami Bumi. Bulan memantulkan cahaya Matahari dan memengaruhi pasang surut laut. Jarak rata-ratanya sekitar 384.400 km dari Bumi.',
        tip: 'Matahari = bintang, Bumi = planet, Bulan = satelit alami.',
      ),
    ],
    facts: [
      'Bumi memerlukan sekitar 8 menit 20 detik untuk menerima cahaya Matahari.',
      'Bulan selalu menunjukkan sisi yang sama ke Bumi karena rotasi dan orbitnya sinkron.',
    ],
    sources: [_nasaSun, _nasaMoon, _nasaPlanets],
    colorA: Color(0xFFFF9F43),
    colorB: Color(0xFFFFC76A),
  ),
  Lesson(
    id: 'astrion-fase-bulan',
    title: 'Fase Bulan',
    categories: ['Astrion'],
    emoji: '🌙',
    summary: 'Mengapa bentuk Bulan tampak berubah dari malam ke malam.',
    level: Level.pemula,
    minutes: 6,
    sections: [
      _s(
        'Kenapa Bulan berubah bentuk?',
        'Bulan tidak menghasilkan cahaya sendiri. Yang kita lihat adalah cahaya Matahari yang dipantulkan oleh permukaan Bulan. Saat Bulan mengorbit Bumi, bagian yang terkena cahaya Matahari terlihat berbeda dari Bumi.',
      ),
      _s(
        'Urutan fase utama',
        'Fase utama Bulan: Bulan baru, sabit awal, kuartal pertama, cembung awal, Bulan purnama, cembung akhir, kuartal terakhir, lalu sabit akhir. Satu siklus fase disebut bulan sinodik, sekitar 29,5 hari.',
      ),
      _s(
        'Kesalahpahaman umum',
        'Fase Bulan bukan disebabkan oleh bayangan Bumi. Bayangan Bumi baru terlibat saat terjadi gerhana Bulan.',
        tip: 'Cara mudah: "waxing" berarti bagian terang bertambah, "waning" berarti berkurang.',
      ),
    ],
    facts: [
      'Satu siklus fase Bulan berlangsung sekitar 29,5 hari.',
      'Istilah "bulan" pada kalender berkaitan dengan siklus fase Bulan.',
    ],
    sources: [_nasaMoon],
    colorA: Color(0xFF6B7FD7),
    colorB: Color(0xFFB7C3FF),
  ),
  Lesson(
    id: 'astrion-gerhana',
    title: 'Gerhana Matahari dan Bulan',
    categories: ['Astrion'],
    emoji: '🌘',
    summary: 'Saat Matahari, Bumi, dan Bulan berada pada satu garis.',
    level: Level.pemula,
    minutes: 7,
    sections: [
      _s(
        'Apa itu gerhana?',
        'Gerhana terjadi ketika satu benda langit masuk ke bayangan benda lain. Dalam sistem Bumi-Matahari-Bulan, ada dua jenis utama: gerhana Matahari dan gerhana Bulan.',
      ),
      _s(
        'Gerhana Matahari',
        'Gerhana Matahari terjadi saat Bulan berada di antara Matahari dan Bumi sehingga menutupi cahaya Matahari sebagian atau seluruhnya. Ini hanya bisa terjadi saat Bulan baru. Jangan pernah melihat gerhana Matahari langsung tanpa pelindung mata khusus.',
      ),
      _s(
        'Gerhana Bulan',
        'Gerhana Bulan terjadi saat Bumi berada di antara Matahari dan Bulan sehingga bayangan Bumi jatuh ke Bulan. Ini terjadi saat Bulan purnama. Bulan bisa tampak kemerahan karena atmosfer Bumi membiaskan cahaya merah.',
        tip: 'Gerhana tidak terjadi setiap bulan karena orbit Bulan sedikit miring terhadap orbit Bumi.',
      ),
    ],
    facts: [
      'Gerhana Matahari total hanya terlihat dari jalur sempit di permukaan Bumi.',
      'Gerhana Bulan bisa dilihat dari wilayah yang sedang mengalami malam.',
    ],
    sources: [_nasaEclipses, _nasaMoon],
    colorA: Color(0xFF2E335A),
    colorB: Color(0xFF8B6FD6),
  ),
  Lesson(
    id: 'astrion-planet-tata-surya',
    title: 'Planet-Planet di Tata Surya',
    categories: ['Astrion'],
    emoji: '🪐',
    summary: 'Mengenal delapan planet yang mengorbit Matahari.',
    level: Level.pemula,
    minutes: 7,
    sections: [
      _s(
        'Urutan planet',
        'Delapan planet di tata surya dari yang terdekat dengan Matahari adalah Merkurius, Venus, Bumi, Mars, Jupiter, Saturnus, Uranus, dan Neptunus.',
      ),
      _s(
        'Planet dalam dan planet luar',
        'Merkurius sampai Mars adalah planet kebumian yang berbatu. Jupiter dan Saturnus adalah raksasa gas, sedangkan Uranus dan Neptunus adalah raksasa es. Sabuk asteroid berada di antara Mars dan Jupiter.',
      ),
      _s(
        'Ciri singkat',
        'Merkurius paling dekat dengan Matahari, Venus paling panas, Bumi memiliki air cair dan kehidupan, Mars dikenal merah, Jupiter terbesar, Saturnus bercincin mencolok, Uranus miring ekstrem, dan Neptunus sangat berangin.',
        tip: 'Pluto sekarang diklasifikasikan sebagai planet katai oleh IAU.',
      ),
    ],
    facts: [
      'Jupiter adalah planet terbesar di tata surya.',
      'Satu tahun di Neptunus sekitar 165 tahun Bumi.',
    ],
    sources: [_nasaPlanets, _nasaSolar],
    colorA: Color(0xFF4C7DFF),
    colorB: Color(0xFF7BC8FF),
  ),
  Lesson(
    id: 'astrion-benda-kecil',
    title: 'Asteroid, Komet, dan Meteor',
    categories: ['Astrion'],
    emoji: '☄️',
    summary: 'Benda-benda kecil tapi penting di tata surya.',
    level: Level.pemula,
    minutes: 6,
    sections: [
      _s(
        'Asteroid',
        'Asteroid adalah benda berbatu yang mengorbit Matahari. Sebagian besar berada di sabuk asteroid antara Mars dan Jupiter. Ukurannya bisa dari sebesar batu sampai ratusan kilometer.',
      ),
      _s(
        'Komet',
        'Komet adalah benda es, debu, dan batu. Saat mendekati Matahari, esnya menguap dan membentuk koma serta ekor yang selalu menjauhi Matahari karena angin Matahari dan tekanan radiasi.',
      ),
      _s(
        'Meteor, meteoroid, meteorit',
        'Meteoroid adalah potongan kecil di ruang angkasa. Ketika masuk atmosfer dan berpijar, disebut meteor. Jika sisanya sampai ke permukaan Bumi, disebut meteorit.',
        tip: 'Nama berubah sesuai lokasi: di luar angkasa = meteoroid, di atmosfer = meteor, di tanah = meteorit.',
      ),
    ],
    facts: [
      'Hujan meteor terjadi saat Bumi melewati jejak debu komet.',
      'Ceres adalah objek terbesar di sabuk asteroid dan tergolong planet katai.',
    ],
    sources: [_nasaSmallBodies, _nasaSolar],
    colorA: Color(0xFF7B5EA7),
    colorB: Color(0xFFFFB36B),
  ),
  Lesson(
    id: 'astrion-langit-malam',
    title: 'Mengenal Langit Malam',
    categories: ['Astrion'],
    emoji: '🌙',
    summary: 'Bintang terang dan rasi utama yang mudah dikenali.',
    level: Level.pemula,
    minutes: 6,
    sections: [
      _s(
        'Mulai dari yang mudah',
        'Langit malam bisa dikenali dengan mencari bintang paling terang dan pola rasi utama. Tidak perlu teleskop untuk mulai belajar; mata telanjang sudah cukup di tempat yang cukup gelap.',
      ),
      _s(
        'Bintang terang',
        'Sirius adalah bintang paling terang di langit malam. Vega, Arcturus, Capella, dan Rigel juga mudah dikenali. Polaris penting karena menandai arah utara.',
      ),
      _s(
        'Rasi utama',
        'Orion mudah dikenali dari tiga bintang sejajar di "sabuk"-nya. Crux membantu menemukan arah selatan di belahan bumi selatan. Ursa Major memiliki asterisma Biduk yang menunjuk ke Polaris.',
        tip: 'Aplikasi peta bintang membantu, tapi coba juga kenali pola dasarnya secara langsung.',
      ),
    ],
    facts: [
      'Polusi cahaya membuat banyak bintang redup sulit terlihat.',
      'Orion terlihat pada musim yang berbeda tergantung belahan bumi.',
    ],
    sources: [_nasaSky, _iau],
    colorA: Color(0xFF243B7A),
    colorB: Color(0xFF6A8BFF),
  ),
  Lesson(
    id: 'astrion-planet-bintang-galaksi',
    title: 'Perbedaan Planet, Bintang, dan Galaksi',
    categories: ['Astrion'],
    emoji: '🌌',
    summary: 'Tiga objek kosmik yang sering tertukar.',
    level: Level.pemula,
    minutes: 6,
    sections: [
      _s(
        'Bintang',
        'Bintang adalah bola gas panas raksasa yang menghasilkan cahaya sendiri lewat reaksi fusi nuklir di intinya. Matahari adalah bintang.',
      ),
      _s(
        'Planet',
        'Planet adalah benda langit yang mengorbit bintang, cukup besar untuk berbentuk hampir bulat, dan telah membersihkan jalur orbitnya. Planet tidak menghasilkan cahaya sendiri; ia memantulkan cahaya bintang.',
      ),
      _s(
        'Galaksi',
        'Galaksi adalah kumpulan sangat besar berisi miliaran bintang, gas, debu, dan materi gelap yang terikat gravitasi. Bumi berada di galaksi Bima Sakti.',
        tip: 'Urutan skala sederhana: planet mengorbit bintang, bintang-bintang berkumpul dalam galaksi.',
      ),
    ],
    facts: [
      'Matahari hanyalah satu dari ratusan miliar bintang di Bima Sakti.',
      'Planet terlihat "tidak berkedip" sejelas bintang karena tampak sebagai piringan kecil, bukan titik cahaya.',
    ],
    sources: [_nasaStars, _nasaPlanets, _nasaUniverse],
    colorA: Color(0xFF8E5BFF),
    colorB: Color(0xFFFF9FD3),
  ),
  Lesson(
    id: 'astrion-skala-alam-semesta',
    title: 'Skala Ukuran di Alam Semesta',
    categories: ['Astrion'],
    emoji: '📏',
    summary: 'Membayangkan betapa besar jarak dan ukuran di luar angkasa.',
    level: Level.pemula,
    minutes: 7,
    sections: [
      _s(
        'Mengapa butuh satuan khusus?',
        'Jarak di luar angkasa sangat besar sehingga kilometer jadi tidak praktis. Astronom memakai satuan astronomi (AU), tahun cahaya, dan parsec.',
      ),
      _s(
        'Satuan jarak',
        '1 AU adalah jarak rata-rata Bumi ke Matahari, sekitar 150 juta km. 1 tahun cahaya adalah jarak yang ditempuh cahaya dalam satu tahun, sekitar 9,46 triliun km. Bintang terdekat setelah Matahari, Proxima Centauri, berjarak sekitar 4,24 tahun cahaya.',
      ),
      _s(
        'Membayangkan skala',
        'Jika Matahari sebesar bola basket, Bumi kira-kira sebesar biji lada beberapa puluh meter darinya, dan Neptunus jauh sekali di ujung lapangan. Galaksi terdekat pun masih jutaan tahun cahaya.',
        tip: 'Cahaya cepat, tapi alam semesta sangat luas. Karena itu melihat bintang jauh juga berarti melihat masa lalunya.',
      ),
    ],
    facts: [
      'Cahaya Matahari butuh sekitar 8 menit 20 detik sampai ke Bumi.',
      'Galaksi Andromeda berjarak sekitar 2,5 juta tahun cahaya.',
    ],
    sources: [_nasaUniverse, _nasaSolar],
    colorA: Color(0xFF2A8D8F),
    colorB: Color(0xFF7ED6C8),
  ),

  // ===================== COSMERA (Menengah) =====================
  Lesson(
    id: 'cosmera-koordinat-langit',
    title: 'Sistem Koordinat Langit',
    categories: ['Cosmera'],
    emoji: '🧭',
    summary:
        'Horizon, ekuator, dan ekliptika untuk menentukan posisi benda langit.',
    level: Level.menengah,
    minutes: 8,
    sections: [
      _s(
        'Mengapa perlu koordinat?',
        'Seperti kota di peta Bumi butuh lintang-bujur, benda langit juga butuh sistem koordinat agar posisinya bisa disebutkan dengan tepat.',
      ),
      _s(
        'Sistem horizon',
        'Sistem horizon memakai acuan posisi pengamat. Altitude adalah tinggi benda langit dari horizon (0° di horizon, 90° di zenit). Azimuth adalah arah sepanjang horizon, biasanya diukur dari utara.',
      ),
      _s(
        'Ekuator langit dan ekliptika',
        'Sistem ekuator memakai deklinasi (seperti lintang) dan right ascension (seperti bujur). Ekliptika adalah jalur semu Matahari di langit selama setahun, akibat orbit Bumi.',
        tip: 'Koordinat horizon berubah tergantung waktu dan lokasi pengamat; koordinat ekuator lebih stabil untuk peta bintang.',
      ),
    ],
    facts: [
      'Zenit adalah titik tepat di atas kepala pengamat.',
      'Zodiak berada di sepanjang jalur ekliptika.',
    ],
    sources: [_iau, _britannica],
    colorA: Color(0xFF3A6EA5),
    colorB: Color(0xFF7FB7D9),
  ),
  Lesson(
    id: 'cosmera-hukum-kepler',
    title: 'Hukum Kepler dan Gerak Planet',
    categories: ['Cosmera'],
    emoji: '🛰️',
    summary: 'Tiga hukum yang menjelaskan bagaimana planet bergerak.',
    level: Level.menengah,
    minutes: 9,
    sections: [
      _s(
        'Latar belakang',
        'Johannes Kepler menganalisis data pengamatan Tycho Brahe dan menemukan bahwa orbit planet bukan lingkaran sempurna, melainkan elips.',
      ),
      _s(
        'Tiga hukum Kepler',
        'Hukum 1: orbit planet berbentuk elips dengan Matahari di salah satu fokus. Hukum 2: garis yang menghubungkan planet dan Matahari menyapu luas sama dalam waktu sama, artinya planet bergerak lebih cepat saat dekat Matahari. Hukum 3: kuadrat periode orbit sebanding dengan pangkat tiga jarak rata-ratanya (T² ∝ a³).',
      ),
      _s(
        'Dampaknya',
        'Hukum Kepler menjelaskan gerak planet, satelit, dan bahkan orbit pesawat ruang angkasa. Newton kemudian menunjukkan bahwa hukum ini akibat gravitasi.',
        tip: 'Titik terdekat dengan Matahari disebut perihelion, terjauh aphelion.',
      ),
    ],
    facts: [
      'Bumi bergerak sedikit lebih cepat saat berada dekat perihelion.',
      'Hukum Kepler juga berlaku untuk eksoplanet yang mengorbit bintang lain.',
    ],
    sources: [_nasaSolar, _britannica],
    colorA: Color(0xFF4E6AF3),
    colorB: Color(0xFF9A8CFF),
  ),
  Lesson(
    id: 'cosmera-gravitasi-newton',
    title: 'Gravitasi Newton',
    categories: ['Cosmera'],
    emoji: '🍎',
    summary: 'Gaya yang menjaga planet, bulan, dan bintang tetap terikat.',
    level: Level.menengah,
    minutes: 8,
    sections: [
      _s(
        'Hukum gravitasi universal',
        'Newton menyatakan bahwa setiap dua benda bermassa saling tarik-menarik. Gaya gravitasinya sebanding dengan massa keduanya dan berbanding terbalik dengan kuadrat jaraknya: F = Gm1m2/r².',
      ),
      _s(
        'Makna dalam astronomi',
        'Gravitasi membuat apel jatuh dan juga membuat Bulan mengorbit Bumi. Orbit adalah keadaan "jatuh terus-menerus" mengelilingi benda bermassa.',
      ),
      _s(
        'Keterbatasan',
        'Hukum Newton sangat akurat untuk banyak kasus, tetapi untuk medan gravitasi sangat kuat atau presisi tinggi, relativitas umum Einstein memberi gambaran yang lebih tepat.',
        tip: 'Jika jarak dua benda menjadi dua kali lipat, gaya gravitasinya turun menjadi seperempat.',
      ),
    ],
    facts: [
      'G adalah konstanta gravitasi universal.',
      'Pasang surut laut terutama dipengaruhi gravitasi Bulan dan Matahari.',
    ],
    sources: [_britannica, _nasaSolar],
    colorA: Color(0xFF6A5ACD),
    colorB: Color(0xFFB39DFF),
  ),
  Lesson(
    id: 'cosmera-struktur-matahari',
    title: 'Struktur Matahari dan Aktivitas Matahari',
    categories: ['Cosmera'],
    emoji: '☀️',
    summary: 'Lapisan Matahari dan fenomena seperti bintik serta flare.',
    level: Level.menengah,
    minutes: 9,
    sections: [
      _s(
        'Lapisan dalam',
        'Inti Matahari adalah tempat fusi hidrogen menjadi helium. Energi bergerak keluar melalui zona radiatif lalu zona konvektif. Suhu inti sekitar 15 juta °C.',
      ),
      _s(
        'Lapisan luar',
        'Fotosfer adalah permukaan yang kita lihat. Di atasnya ada kromosfer dan korona. Korona sangat panas dan terlihat jelas saat gerhana Matahari total.',
      ),
      _s(
        'Aktivitas Matahari',
        'Bintik Matahari adalah daerah lebih dingin dengan medan magnet kuat. Flare dan CME (lontaran massa korona) dapat mengganggu satelit, komunikasi radio, dan memicu aurora di Bumi.',
        tip: 'Siklus aktivitas Matahari berlangsung sekitar 11 tahun.',
      ),
    ],
    facts: [
      'Matahari menyusun sekitar 99,8% massa tata surya.',
      'Aurora adalah efek interaksi partikel Matahari dengan medan magnet Bumi.',
    ],
    sources: [_nasaSun],
    colorA: Color(0xFFFFA726),
    colorB: Color(0xFFFFD36E),
  ),
  Lesson(
    id: 'cosmera-jenis-bintang-hr',
    title: 'Jenis-Jenis Bintang dan Diagram HR',
    categories: ['Cosmera'],
    emoji: '🔭',
    summary: 'Mengelompokkan bintang berdasarkan suhu, warna, dan luminositas.',
    level: Level.menengah,
    minutes: 10,
    sections: [
      _s(
        'Kelas spektrum',
        'Bintang diklasifikasikan berdasarkan suhu permukaannya: O, B, A, F, G, K, M (dari paling panas ke paling dingin). Matahari adalah bintang tipe G. Warna bintang berkaitan dengan suhu: biru lebih panas, merah lebih dingin.',
      ),
      _s(
        'Diagram Hertzsprung-Russell',
        'Diagram HR memetakan bintang berdasarkan luminositas (atau magnitudo) dan suhu (atau kelas spektrum). Pola pentingnya adalah deret utama, raksasa, superraksasa, dan katai putih.',
      ),
      _s(
        'Membaca diagram HR',
        'Sebagian besar bintang berada di deret utama. Bintang besar panas berada di kiri atas, bintang kecil dingin di kanan bawah. Raksasa terang tapi lebih dingin berada di kanan atas.',
        tip: 'Posisi bintang di diagram HR membantu astronom memperkirakan tahap evolusinya.',
      ),
    ],
    facts: [
      'Matahari berada di deret utama.',
      'Katai putih kecil tetapi sangat padat dan panas.',
    ],
    sources: [_nasaStars, _britannica],
    colorA: Color(0xFF6C63FF),
    colorB: Color(0xFFFFB3D9),
  ),
  Lesson(
    id: 'cosmera-evolusi-bintang',
    title: 'Evolusi Bintang',
    categories: ['Cosmera'],
    emoji: '💥',
    summary: 'Perjalanan hidup bintang dari lahir hingga mati.',
    level: Level.menengah,
    minutes: 10,
    sections: [
      _s(
        'Kelahiran bintang',
        'Bintang lahir dari awan gas dan debu (nebula) yang runtuh akibat gravitasi. Saat inti cukup panas dan padat, fusi hidrogen menyala dan bintang memasuki deret utama.',
      ),
      _s(
        'Hidup di deret utama',
        'Di deret utama, bintang menyeimbangkan gravitasi ke dalam dengan tekanan dari fusi. Massa menentukan nasib bintang: bintang bermassa besar hidup lebih singkat karena membakar bahan bakar lebih cepat.',
      ),
      _s(
        'Akhir kehidupan',
        'Bintang seperti Matahari akan menjadi raksasa merah lalu melepaskan selubung luar dan menyisakan katai putih. Bintang sangat masif bisa meledak sebagai supernova dan menyisakan bintang neutron atau lubang hitam.',
        tip: 'Unsur berat seperti besi, emas, dan uranium terbentuk melalui proses di bintang dan supernova.',
      ),
    ],
    facts: [
      'Matahari diperkirakan akan tetap di deret utama sekitar 5 miliar tahun lagi.',
      'Supernova dapat menyinari seluruh galaksi untuk sementara waktu.',
    ],
    sources: [_nasaStars, _nasaUniverse],
    colorA: Color(0xFFFF7A59),
    colorB: Color(0xFFFFC371),
  ),
  Lesson(
    id: 'cosmera-bima-sakti',
    title: 'Galaksi Bima Sakti',
    categories: ['Cosmera'],
    emoji: '🌌',
    summary: 'Rumah galaksi kita: struktur, ukuran, dan isinya.',
    level: Level.menengah,
    minutes: 8,
    sections: [
      _s(
        'Apa itu Bima Sakti?',
        'Bima Sakti adalah galaksi spiral berbatang tempat tata surya kita berada. Ia berisi ratusan miliar bintang, gas, debu, dan materi gelap.',
      ),
      _s(
        'Struktur',
        'Bima Sakti memiliki piringan spiral, tonjolan pusat (bulge), dan halo. Tata surya berada di lengan Orion, sekitar 27.000 tahun cahaya dari pusat galaksi.',
      ),
      _s(
        'Pusat galaksi',
        'Di pusat Bima Sakti terdapat lubang hitam supermasif bernama Sagittarius A*. Bintang-bintang dekat pusat bergerak sangat cepat akibat gravitasinya.',
        tip: 'Pita bercahaya "Bima Sakti" di langit malam adalah tampilan piringan galaksi kita dari dalam.',
      ),
    ],
    facts: [
      'Diameter Bima Sakti diperkirakan sekitar 100.000 tahun cahaya.',
      'Matahari mengorbit pusat galaksi sekitar sekali setiap 225–250 juta tahun.',
    ],
    sources: [_nasaUniverse, _esa],
    colorA: Color(0xFF5A4FCF),
    colorB: Color(0xFF9D8CFF),
  ),
  Lesson(
    id: 'cosmera-jenis-galaksi',
    title: 'Jenis-Jenis Galaksi',
    categories: ['Cosmera'],
    emoji: '🌀',
    summary: 'Spiral, elips, dan tak beraturan: bentuk-bentuk galaksi.',
    level: Level.menengah,
    minutes: 8,
    sections: [
      _s(
        'Galaksi spiral',
        'Galaksi spiral memiliki piringan dengan lengan spiral. Banyak mengandung gas dan bintang muda. Bima Sakti dan Andromeda adalah contohnya.',
      ),
      _s(
        'Galaksi elips',
        'Galaksi elips berbentuk bulat hingga lonjong, umumnya berisi bintang lebih tua dan lebih sedikit gas. Bintang baru jarang terbentuk di sini.',
      ),
      _s(
        'Galaksi tak beraturan dan interaksi',
        'Galaksi tak beraturan tidak memiliki bentuk jelas, sering akibat tabrakan atau gangguan gravitasi. Galaksi juga bisa bertabrakan dan bergabung; Bima Sakti dan Andromeda diperkirakan akan bertemu miliaran tahun lagi.',
        tip: 'Klasifikasi Hubble membagi galaksi menjadi spiral, elips, dan lentikular/irregular.',
      ),
    ],
    facts: [
      'Galaksi Andromeda adalah galaksi besar terdekat dengan Bima Sakti.',
      'Tabrakan galaksi dapat memicu gelombang pembentukan bintang baru.',
    ],
    sources: [_nasaUniverse, _esa],
    colorA: Color(0xFF7B4FB0),
    colorB: Color(0xFFFF9BC1),
  ),
  Lesson(
    id: 'cosmera-dark-matter-energy-intro',
    title: 'Pengantar Materi Gelap dan Energi Gelap',
    categories: ['Cosmera'],
    emoji: '🕳️',
    summary: 'Dua komponen misterius yang mendominasi alam semesta.',
    level: Level.menengah,
    minutes: 9,
    sections: [
      _s(
        'Masalah massa yang hilang',
        'Saat astronom mengukur gerak bintang di galaksi, ternyata ada massa tambahan yang tidak terlihat. Gravitasi ekstra ini disebut efek materi gelap.',
      ),
      _s(
        'Materi gelap',
        'Materi gelap tidak memancarkan cahaya, tetapi memengaruhi gravitasi. Ia membantu menjaga galaksi tetap terikat. Materi gelap menyusun sekitar 27% isi energi-massa alam semesta.',
      ),
      _s(
        'Energi gelap',
        'Energi gelap adalah istilah untuk penyebab percepatan perluasan alam semesta. Energi gelap menyusun sekitar 68% alam semesta, sementara materi biasa hanya sekitar 5%.',
        tip: 'Nama "gelap" bukan berarti hitam seperti bayangan, tetapi karena kita belum bisa mendeteksinya secara langsung.',
      ),
    ],
    facts: [
      'Sekitar 95% alam semesta bukan materi biasa yang kita kenal.',
      'Bukti materi gelap salah satunya datang dari kurva rotasi galaksi.',
    ],
    sources: [_nasaUniverse, _nasaAstro],
    colorA: Color(0xFF2C2F6B),
    colorB: Color(0xFF6B5FD6),
  ),
  Lesson(
    id: 'cosmera-teleskop',
    title: 'Teleskop',
    categories: ['Cosmera'],
    emoji: '🔭',
    summary: 'Mata manusia untuk melihat lebih jauh: optik, radio, antariksa.',
    level: Level.menengah,
    minutes: 8,
    sections: [
      _s(
        'Teleskop optik',
        'Teleskop optik mengumpulkan cahaya tampak. Ada dua jenis utama: refraktor (lensa) dan reflektor (cermin). Cermin besar bisa mengumpulkan lebih banyak cahaya sehingga objek redup terlihat.',
      ),
      _s(
        'Teleskop radio',
        'Teleskop radio menangkap gelombang radio dari luar angkasa. Radio bisa menembus awan dan debu, sehingga objek seperti pusat galaksi bisa dipelajari.',
      ),
      _s(
        'Teleskop antariksa',
        'Teleskop di luar angkasa, seperti Hubble dan James Webb, menghindari gangguan atmosfer Bumi. Webb mengamati inframerah untuk melihat galaksi jauh dan pembentukan bintang.',
        tip: 'Atmosfer Bumi melindungi kita, tetapi juga menyerap sebagian cahaya dari luar angkasa.',
      ),
    ],
    facts: [
      'Teleskop James Webb mengamati terutama dalam inframerah.',
      'Teleskop radio bisa sangat besar, bahkan berupa susunan banyak antena.',
    ],
    sources: [_nasaTelescope, _nasaWebb, _eso],
    colorA: Color(0xFF2E86AB),
    colorB: Color(0xFF7BD3EA),
  ),
  Lesson(
    id: 'cosmera-spektrum-spektroskopi',
    title: 'Spektrum Cahaya dan Spektroskopi Dasar',
    categories: ['Cosmera'],
    emoji: '🌈',
    summary: 'Membaca sidik jari cahaya untuk mengetahui isi bintang.',
    level: Level.menengah,
    minutes: 9,
    sections: [
      _s(
        'Spektrum cahaya',
        'Cahaya putih bisa diurai menjadi warna-warna seperti pelangi. Dalam astronomi, cahaya dari bintang dipecah menjadi spektrum untuk dipelajari.',
      ),
      _s(
        'Garis spektrum',
        'Setiap unsur menyerap atau memancarkan cahaya pada panjang gelombang tertentu. Garis-garis ini seperti sidik jari yang menunjukkan unsur penyusun bintang atau gas.',
      ),
      _s(
        'Apa yang bisa diketahui?',
        'Dari spektroskopi, astronom dapat mengetahui komposisi, suhu, kecepatan, dan arah gerak benda langit. Efek Doppler membuat garis spektrum bergeser jika objek mendekat atau menjauh.',
        tip: 'Pergeseran ke merah (redshift) sering menunjukkan objek menjauh.',
      ),
    ],
    facts: [
      'Helium pertama kali dikenali dari spektrum Matahari sebelum ditemukan di Bumi.',
      'Spektroskopi adalah alat utama astrofisika modern.',
    ],
    sources: [_nasaAstro, _britannica],
    colorA: Color(0xFF00A8A8),
    colorB: Color(0xFF8BE0C7),
  ),

  // ===================== ASTROVEX (Lanjut) =====================
  Lesson(
    id: 'astrovex-mekanika-orbit',
    title: 'Mekanika Benda Langit',
    categories: ['Astrovex'],
    emoji: '🪐',
    summary: 'Orbit, energi, dan masalah dua benda.',
    level: Level.lanjutan,
    minutes: 12,
    premium: true,
    sections: [
      _s(
        'Masalah dua benda',
        'Masalah dua benda mempelajari gerak dua objek yang saling memengaruhi lewat gravitasi, misalnya Bumi-Bulan atau bintang-planet. Solusinya menghasilkan orbit berbentuk kerucut: lingkaran, elips, parabola, atau hiperbola.',
      ),
      _s(
        'Energi orbit',
        'Energi total orbit menentukan bentuk lintasan. Orbit elips memiliki energi total negatif (terikat), parabola nol (batas lepas), dan hiperbola positif (tidak terikat).',
      ),
      _s(
        'Parameter orbit',
        'Orbit dijelaskan dengan elemen seperti sumbu semi-mayor, eksentrisitas, inklinasi, dan periode. Parameter ini penting untuk satelit, misi antariksa, dan studi eksoplanet.',
        tip: 'Kecepatan lepas Bumi sekitar 11,2 km/s dari permukaan.',
      ),
    ],
    facts: [
      'Orbit elips adalah yang paling umum untuk planet dan satelit terikat.',
      'Eksentrisitas 0 berarti lingkaran sempurna.',
    ],
    sources: [_nasaSolar, _britannica],
    colorA: Color(0xFF3D3A8A),
    colorB: Color(0xFF7A6BFF),
  ),
  Lesson(
    id: 'astrovex-fisika-bintang',
    title: 'Fisika Bintang',
    categories: ['Astrovex'],
    emoji: '🔥',
    summary: 'Struktur internal, fusi nuklir, dan evolusi detail bintang.',
    level: Level.lanjutan,
    minutes: 12,
    premium: true,
    sections: [
      _s(
        'Keseimbangan bintang',
        'Bintang stabil karena keseimbangan hidrostatik: gravitasi menarik ke dalam, sementara tekanan gas dan radiasi mendorong ke luar. Jika keseimbangan ini berubah, bintang berevolusi.',
      ),
      _s(
        'Fusi nuklir',
        'Di inti bintang, inti atom ringan bergabung menjadi lebih berat dan melepaskan energi. Bintang deret utama terutama mengubah hidrogen menjadi helium melalui rantai proton-proton atau siklus CNO.',
      ),
      _s(
        'Evolusi detail',
        'Saat hidrogen inti habis, inti menyusut dan memanas. Bintang dapat mulai memfusi helium menjadi karbon/oksigen. Massa menentukan tahap akhir: katai putih, bintang neutron, atau lubang hitam.',
        tip: 'Siklus CNO dominan pada bintang yang lebih masif dan lebih panas dari Matahari.',
      ),
    ],
    facts: [
      'Matahari mengubah sekitar 4 juta ton massa menjadi energi tiap detik.',
      'Bintang neutron sangat padat: satu sendok teh materinya bisa bermassa miliaran ton.',
    ],
    sources: [_nasaStars, _nasaAstro],
    colorA: Color(0xFFFF6A3D),
    colorB: Color(0xFFFFC06A),
  ),
  Lesson(
    id: 'astrovex-medium-antarbintang',
    title: 'Medium Antar Bintang dan Pembentukan Bintang',
    categories: ['Astrovex'],
    emoji: '🌫️',
    summary: 'Gas dan debu antar bintang sebagai bahan baku bintang baru.',
    level: Level.lanjutan,
    minutes: 11,
    premium: true,
    sections: [
      _s(
        'Medium antar bintang (ISM)',
        'ISM adalah materi di antara bintang: gas (terutama hidrogen dan helium), debu, dan medan magnet. Kerapatannya sangat rendah dibanding udara Bumi, tetapi jumlah totalnya sangat besar di galaksi.',
      ),
      _s(
        'Awan molekul',
        'Bintang terbentuk di awan molekul yang dingin dan padat. Ketika bagian awan runtuh karena gravitasi, terbentuk protobintang yang terus mengumpulkan materi.',
      ),
      _s(
        'Umpan balik bintang',
        'Bintang muda memancarkan radiasi dan angin bintang yang dapat memanaskan atau mengusir gas sekitarnya. Supernova juga memperkaya ISM dengan unsur berat.',
        tip: 'Debu antar bintang ikut penting karena membantu pendinginan awan dan pembentukan molekul.',
      ),
    ],
    facts: [
      'Nebula adalah bagian ISM yang terlihat mencolok.',
      'Unsur penyusun planet dan tubuh manusia berasal dari daur ulang materi bintang.',
    ],
    sources: [_nasaStars, _eso],
    colorA: Color(0xFF546E7A),
    colorB: Color(0xFFB0BEC5),
  ),
  Lesson(
    id: 'astrovex-dinamika-galaksi',
    title: 'Dinamika Galaksi',
    categories: ['Astrovex'],
    emoji: '🌀',
    summary: 'Gerak bintang dan materi dalam galaksi.',
    level: Level.lanjutan,
    minutes: 11,
    premium: true,
    sections: [
      _s(
        'Rotasi galaksi',
        'Bintang dan gas mengorbit pusat galaksi. Kurva rotasi galaksi menunjukkan kecepatan orbit terhadap jarak dari pusat.',
      ),
      _s(
        'Bukti materi gelap',
        'Jika hanya massa tampak yang dihitung, bintang luar seharusnya bergerak lebih lambat. Kenyataannya kecepatannya tetap tinggi, menunjukkan adanya massa gelap.',
      ),
      _s(
        'Interaksi dan merger',
        'Galaksi saling memengaruhi lewat gravitasi. Pertemuan galaksi dapat mengubah bentuk, memicu pembentukan bintang, dan menggerakkan gas menuju pusat.',
        tip: 'Dinamika galaksi menggabungkan pengamatan kecepatan, simulasi, dan hukum gravitasi.',
      ),
    ],
    facts: [
      'Kurva rotasi datar adalah salah satu bukti kuat materi gelap.',
      'Galaksi satelit juga mengorbit galaksi yang lebih besar.',
    ],
    sources: [_nasaUniverse, _esa],
    colorA: Color(0xFF5C4DB1),
    colorB: Color(0xFF9A86E8),
  ),
  Lesson(
    id: 'astrovex-kosmologi-modern',
    title: 'Kosmologi Modern',
    categories: ['Astrovex'],
    emoji: '🌌',
    summary: 'Big Bang, CMB, dan parameter kosmologi.',
    level: Level.lanjutan,
    minutes: 12,
    premium: true,
    sections: [
      _s(
        'Model Big Bang',
        'Kosmologi modern menjelaskan bahwa alam semesta mengembang dari keadaan awal yang sangat panas dan padat sekitar 13,8 miliar tahun lalu. Ini bukan ledakan di ruang kosong, melainkan perluasan ruang itu sendiri.',
      ),
      _s(
        'CMB',
        'Cosmic Microwave Background (CMB) adalah radiasi sisa dari alam semesta awal. CMB menjadi bukti kuat model Big Bang dan memberi informasi tentang usia, komposisi, dan geometri alam semesta.',
      ),
      _s(
        'Parameter kosmologi',
        'Kosmolog memakai parameter seperti konstanta Hubble, kepadatan materi, energi gelap, dan kelengkungan untuk menggambarkan evolusi alam semesta.',
        tip: 'Peta CMB sangat halus, tetapi fluktuasi kecilnya menjadi benih struktur galaksi.',
      ),
    ],
    facts: [
      'Usia alam semesta diperkirakan sekitar 13,8 miliar tahun.',
      'CMB ditemukan secara tak sengaja oleh Penzias dan Wilson pada 1965.',
    ],
    sources: [_nasaUniverse, _nasaAstro],
    colorA: Color(0xFF1E2A78),
    colorB: Color(0xFF6C63FF),
  ),
  Lesson(
    id: 'astrovex-lubang-hitam-relativitas',
    title: 'Lubang Hitam dan Relativitas Umum',
    categories: ['Astrovex'],
    emoji: '⚫',
    summary: 'Gravitasi ekstrem dan lengkungan ruang-waktu.',
    level: Level.lanjutan,
    minutes: 12,
    premium: true,
    sections: [
      _s(
        'Relativitas umum',
        'Einstein menjelaskan gravitasi bukan sebagai gaya tarik biasa, tetapi sebagai kelengkungan ruang-waktu akibat massa dan energi. Benda bergerak mengikuti lengkungan ini.',
      ),
      _s(
        'Lubang hitam',
        'Lubang hitam terbentuk ketika massa sangat besar terkonsentrasi dalam ruang kecil. Horizon peristiwa adalah batas di mana tidak ada cahaya yang bisa keluar.',
      ),
      _s(
        'Bukti pengamatan',
        'Lubang hitam dideteksi lewat efek gravitasinya, piringan akresi panas, jet, gelombang gravitasi dari penggabungan, dan pencitraan bayangan oleh Event Horizon Telescope.',
        tip: 'Lubang hitam tidak "menyedot" segalanya dari jauh; pada jarak cukup jauh gravitasinya mirip benda bermassa sama.',
      ),
    ],
    facts: [
      'Sagittarius A* adalah lubang hitam supermasif di pusat Bima Sakti.',
      'Gelombang gravitasi pertama dari penggabungan lubang hitam terdeteksi pada 2015.',
    ],
    sources: [_nasaBlackHoles, _nasaUniverse],
    colorA: Color(0xFF1A1A2E),
    colorB: Color(0xFF6C63FF),
  ),
  Lesson(
    id: 'astrovex-eksoplanet',
    title: 'Eksoplanet dan Metode Deteksi',
    categories: ['Astrovex'],
    emoji: '🪐',
    summary: 'Planet di luar tata surya dan cara menemukannya.',
    level: Level.lanjutan,
    minutes: 10,
    premium: true,
    sections: [
      _s(
        'Apa itu eksoplanet?',
        'Eksoplanet adalah planet yang mengorbit bintang selain Matahari. Ribuan eksoplanet telah ditemukan dengan ukuran dan lingkungan yang sangat beragam.',
      ),
      _s(
        'Metode transit',
        'Saat planet melintas di depan bintangnya, kecerahan bintang turun sedikit secara berkala. Metode ini memberi ukuran planet dan periodenya.',
      ),
      _s(
        'Kecepatan radial dan metode lain',
        'Metode kecepatan radial mendeteksi goyangan kecil bintang akibat tarikan gravitasi planet. Metode lain termasuk pencitraan langsung, mikrolensa gravitasi, dan astrometri.',
        tip: 'Kombinasi transit dan kecepatan radial bisa memberi massa jenis planet.',
      ),
    ],
    facts: [
      'Misi Kepler dan TESS sangat berjasa menemukan eksoplanet.',
      'Beberapa eksoplanet berada di zona layak huni, tetapi itu tidak otomatis berarti ada kehidupan.',
    ],
    sources: [_nasaExoplanets, _nasaAstro],
    colorA: Color(0xFF2D8C7F),
    colorB: Color(0xFF7DE2D1),
  ),
  Lesson(
    id: 'astrovex-radiasi',
    title: 'Astrofisika Radiasi dan Transfer Radiasi',
    categories: ['Astrovex'],
    emoji: '📡',
    summary:
        'Bagaimana cahaya lahir, bergerak, dan berinteraksi dengan materi.',
    level: Level.lanjutan,
    minutes: 11,
    premium: true,
    sections: [
      _s(
        'Radiasi dalam astrofisika',
        'Hampir semua informasi astronomi datang dari radiasi elektromagnetik. Memahami cara radiasi dibuat dan diubah sangat penting untuk menafsirkan data.',
      ),
      _s(
        'Proses dasar',
        'Radiasi dapat dipancarkan, diserap, disebarkan, atau diteruskan oleh materi. Contohnya: spektrum benda hitam, garis emisi/absorpsi, dan hamburan.',
      ),
      _s(
        'Transfer radiasi',
        'Transfer radiasi mempelajari bagaimana intensitas cahaya berubah saat melewati medium seperti atmosfer bintang, awan gas, atau debu antar bintang.',
        tip: 'Spektrum bintang membawa informasi dari lapisan-lapisan yang berbeda di atmosfernya.',
      ),
    ],
    facts: [
      'Hukum Planck menjelaskan spektrum radiasi benda hitam.',
      'Debu antar bintang dapat memerahkan dan meredupkan cahaya bintang.',
    ],
    sources: [_nasaAstro, _britannica],
    colorA: Color(0xFF00897B),
    colorB: Color(0xFF80CBC4),
  ),
  Lesson(
    id: 'astrovex-instrumentasi',
    title: 'Instrumentasi Astronomi Lanjut',
    categories: ['Astrovex'],
    emoji: '🛰️',
    summary: 'Detektor, optik adaptif, dan instrumen presisi tinggi.',
    level: Level.lanjutan,
    minutes: 10,
    premium: true,
    sections: [
      _s(
        'Detektor modern',
        'Astronomi modern memakai CCD/CMOS, detektor inframerah, dan sensor radio. Detektor mengubah foton atau sinyal menjadi data digital untuk dianalisis.',
      ),
      _s(
        'Optik adaptif dan interferometri',
        'Optik adaptif memperbaiki efek turbulensi atmosfer secara real-time. Interferometri menggabungkan beberapa teleskop untuk memperoleh resolusi setara teleskop sangat besar.',
      ),
      _s(
        'Kalibrasi dan data',
        'Data astronomi harus dikalibrasi terhadap noise, bias, dan efek instrumen. Tanpa kalibrasi, hasil ilmiah bisa salah.',
        tip: 'Citra astronomi indah juga merupakan data ilmiah yang terukur.',
      ),
    ],
    facts: [
      'Event Horizon Telescope memakai interferometri garis dasar sangat panjang.',
      'Optik adaptif memakai bintang panduan alami atau laser.',
    ],
    sources: [_eso, _nasaTelescope],
    colorA: Color(0xFF455A64),
    colorB: Color(0xFF90A4AE),
  ),
  Lesson(
    id: 'astrovex-dark-matter-energy-lanjut',
    title: 'Materi Gelap dan Energi Gelap Lebih Dalam',
    categories: ['Astrovex'],
    emoji: '🌑',
    summary: 'Bukti, kandidat, dan dampaknya pada nasib alam semesta.',
    level: Level.lanjutan,
    minutes: 12,
    premium: true,
    sections: [
      _s(
        'Bukti materi gelap',
        'Bukti materi gelap meliputi kurva rotasi galaksi, lensa gravitasi, dinamika gugus galaksi, dan pola CMB. Semua menunjukkan massa tambahan yang tidak terlihat.',
      ),
      _s(
        'Kandidat dan pencarian',
        'Kandidat materi gelap termasuk partikel baru seperti WIMP atau axion. Pencarian dilakukan lewat detektor bawah tanah, tumbukan partikel, dan sinyal astronomi.',
      ),
      _s(
        'Energi gelap dan nasib alam semesta',
        'Energi gelap mempercepat perluasan alam semesta. Sifatnya memengaruhi masa depan kosmos: terus mengembang, melambat, atau skenario ekstrem lain tergantung model.',
        tip: 'Materi gelap menarik lewat gravitasi; energi gelap mendorong percepatan perluasan.',
      ),
    ],
    facts: [
      'Lensa gravitasi bisa memetakan distribusi materi gelap.',
      'Energi gelap masih menjadi salah satu misteri terbesar fisika modern.',
    ],
    sources: [_nasaUniverse, _nasaAstro, _esa],
    colorA: Color(0xFF1C1B3A),
    colorB: Color(0xFF8E7CC3),
  ),
];

const List<String> lessonLevels = ['Astrion', 'Cosmera', 'Astrovex'];
