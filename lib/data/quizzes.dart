import '../models/lesson.dart';
import '../models/quiz.dart';

const _nasa = LessonSource(label: 'NASA', url: 'https://science.nasa.gov/');
const _iau = LessonSource(label: 'IAU', url: 'https://www.iau.org/');
const _britannica = LessonSource(
  label: 'Britannica — Astronomy',
  url: 'https://www.britannica.com/science/astronomy',
);

QuizQuestion _q(String p, List<String> o, int c, String e, {LessonSource? s}) =>
    QuizQuestion(
      prompt: p,
      options: o,
      correctIndex: c,
      explanation: e,
      source: s ?? _nasa,
    );

final List<Quiz> quizzes = [
  Quiz(
    lessonId: 'astrion-astronomi',
    questions: [
      _q(
        'Astronomi adalah ilmu yang mempelajari...',
        [
          'benda langit dan fenomena alam semesta',
          'ramalan nasib manusia',
          'cuaca di Bumi saja',
          'batuan bumi saja',
        ],
        0,
        'Astronomi mempelajari benda langit dan fenomena di luar atmosfer Bumi secara ilmiah.',
      ),
      _q(
        'Contoh objek yang dipelajari astronomi adalah...',
        [
          'bintang dan planet',
          'daun dan akar',
          'gunung berapi saja',
          'ikan laut',
        ],
        0,
        'Bintang, planet, galaksi, dan nebula adalah objek kajian astronomi.',
      ),
      _q(
        'Astronomi berbeda dari astrologi karena astronomi...',
        [
          'berbasis bukti dan pengamatan ilmiah',
          'menggunakan ramalan zodiak',
          'tidak memakai matematika',
          'hanya mitos',
        ],
        0,
        'Astronomi menggunakan metode ilmiah, data, dan pengamatan.',
        s: _britannica,
      ),
      _q(
        'Manfaat astronomi bagi kehidupan adalah...',
        [
          'membantu navigasi dan pengembangan teknologi',
          'membuat hujan turun',
          'mengubah musim sesuka hati',
          'menghentikan siang malam',
        ],
        0,
        'Astronomi membantu navigasi, kalender, dan mendorong teknologi pencitraan.',
      ),
    ],
  ),
  Quiz(
    lessonId: 'astrion-bola-langit',
    questions: [
      _q(
        'Bola langit adalah...',
        [
          'bola khayal untuk memetakan posisi benda langit',
          'bola fisik yang mengelilingi Bumi',
          'lapisan atmosfer',
          'orbit Bulan',
        ],
        0,
        'Bola langit adalah model khayal untuk memudahkan pemetaan langit.',
      ),
      _q(
        'Jumlah konstelasi resmi yang diakui IAU adalah...',
        ['88', '12', '50', '100'],
        0,
        'IAU menetapkan 88 konstelasi resmi.',
        s: _iau,
      ),
      _q(
        'Bintang dalam satu konstelasi...',
        [
          'tampak berdekatan dari Bumi tapi jaraknya bisa sangat berbeda',
          'selalu berjarak sama',
          'selalu satu keluarga planet',
          'berada di galaksi lain semua',
        ],
        0,
        'Pola konstelasi adalah tampilan dari Bumi, bukan kedekatan fisik sebenarnya.',
      ),
      _q(
        'Polaris penting karena...',
        [
          'berada dekat kutub langit utara',
          'paling besar di tata surya',
          'mengorbit Bumi',
          'menyebabkan gerhana',
        ],
        0,
        'Polaris hampir menunjuk arah utara.',
      ),
    ],
  ),
  Quiz(
    lessonId: 'astrion-matahari-bulan-bumi',
    questions: [
      _q(
        'Bumi berotasi menyebabkan...',
        ['siang dan malam', 'musim hujan saja', 'fase Bulan', 'gerhana'],
        0,
        'Rotasi Bumi pada porosnya menyebabkan pergantian siang dan malam.',
      ),
      _q(
        'Matahari adalah...',
        ['bintang', 'planet', 'satelit', 'asteroid'],
        0,
        'Matahari adalah bintang pusat tata surya.',
      ),
      _q(
        'Bulan adalah...',
        ['satelit alami Bumi', 'planet kecil', 'bintang redup', 'komet'],
        0,
        'Bulan mengorbit Bumi sebagai satelit alami.',
      ),
      _q(
        'Cahaya Matahari sampai ke Bumi sekitar...',
        ['8 menit 20 detik', '1 detik', '1 jam', '1 hari'],
        0,
        'Jarak Bumi-Matahari membuat cahaya butuh sekitar 8 menit 20 detik.',
      ),
    ],
  ),
  Quiz(
    lessonId: 'astrion-fase-bulan',
    questions: [
      _q(
        'Fase Bulan terjadi karena...',
        [
          'bagian Bulan yang terkena Matahari terlihat berbeda dari Bumi',
          'bayangan Bumi setiap malam',
          'Bulan berubah ukuran',
          'Matahari padam',
        ],
        0,
        'Fase adalah perubahan sudut pandang kita terhadap sisi Bulan yang tersinari.',
      ),
      _q(
        'Satu siklus fase Bulan berlangsung sekitar...',
        ['29,5 hari', '7 hari', '365 hari', '24 jam'],
        0,
        'Siklus sinodik Bulan sekitar 29,5 hari.',
      ),
      _q(
        'Fase saat Bulan terlihat penuh adalah...',
        ['Bulan purnama', 'Bulan baru', 'kuartal pertama', 'sabit akhir'],
        0,
        'Saat sisi yang menghadap Bumi tersinari penuh, terlihat Bulan purnama.',
      ),
      _q(
        'Fase Bulan bukan disebabkan oleh...',
        [
          'bayangan Bumi',
          'posisi Bulan mengorbit Bumi',
          'cahaya Matahari',
          'sudut pandang pengamat',
        ],
        0,
        'Bayangan Bumi menyebabkan gerhana Bulan, bukan fase biasa.',
      ),
    ],
  ),
  Quiz(
    lessonId: 'astrion-gerhana',
    questions: [
      _q(
        'Gerhana Matahari terjadi saat...',
        [
          'Bulan di antara Matahari dan Bumi',
          'Bumi di antara Matahari dan Bulan',
          'Matahari di antara Bumi dan Bulan',
          'Bulan di belakang Bumi',
        ],
        0,
        'Bulan menutupi cahaya Matahari dari pandangan Bumi.',
      ),
      _q(
        'Gerhana Bulan terjadi saat fase...',
        ['Bulan purnama', 'Bulan baru', 'sabit awal', 'kuartal pertama'],
        0,
        'Gerhana Bulan terjadi ketika Bumi berada di antara Matahari dan Bulan purnama.',
      ),
      _q(
        'Gerhana tidak terjadi setiap bulan karena...',
        [
          'orbit Bulan sedikit miring',
          'Matahari terlalu kecil',
          'Bumi tidak berputar',
          'Bulan tidak mengorbit',
        ],
        0,
        'Kemiringan orbit Bulan membuat bayangan tidak selalu sejajar.',
      ),
      _q(
        'Saat gerhana Matahari kita harus...',
        [
          'tidak melihat langsung tanpa pelindung khusus',
          'melihat langsung dengan mata',
          'memakai kacamata biasa',
          'melihat lewat air',
        ],
        0,
        'Melihat Matahari langsung bisa merusak mata.',
      ),
    ],
  ),
  Quiz(
    lessonId: 'cosmera-hukum-kepler',
    questions: [
      _q(
        'Bentuk orbit planet menurut Kepler adalah...',
        ['elips', 'segitiga', 'persegi', 'garis lurus'],
        0,
        'Hukum I Kepler: orbit planet berbentuk elips.',
      ),
      _q(
        'Planet bergerak lebih cepat saat...',
        [
          'lebih dekat ke Matahari',
          'lebih jauh dari Matahari',
          'di malam hari',
          'saat gerhana',
        ],
        0,
        'Hukum II Kepler menjelaskan planet lebih cepat di perihelion.',
      ),
      _q(
        'Hukum III Kepler menghubungkan periode orbit dengan...',
        [
          'jarak rata-rata planet',
          'warna planet',
          'jumlah bulan',
          'suhu planet',
        ],
        0,
        'T² sebanding dengan a³.',
      ),
      _q(
        'Titik terdekat planet dengan Matahari disebut...',
        ['perihelion', 'aphelion', 'zenit', 'ekuator'],
        0,
        'Perihelion adalah titik terdekat, aphelion terjauh.',
      ),
    ],
  ),
  Quiz(
    lessonId: 'astrovex-lubang-hitam-relativitas',
    questions: [
      _q(
        'Relativitas umum menjelaskan gravitasi sebagai...',
        [
          'kelengkungan ruang-waktu',
          'angin kosmik',
          'cahaya bulan',
          'gelombang laut',
        ],
        0,
        'Massa dan energi melengkungkan ruang-waktu.',
      ),
      _q(
        'Horizon peristiwa adalah...',
        [
          'batas di mana cahaya tidak bisa keluar',
          'permukaan bintang',
          'orbit Bumi',
          'lapisan atmosfer',
        ],
        0,
        'Di dalam horizon peristiwa, cahaya pun tidak bisa lolos.',
      ),
      _q(
        'Bukti keberadaan lubang hitam dapat diperoleh dari...',
        [
          'efek gravitasi dan gelombang gravitasi',
          'bau di ruang angkasa',
          'warna langit biru',
          'pasang surut saja',
        ],
        0,
        'Lubang hitam dideteksi lewat efeknya pada lingkungan sekitar.',
      ),
      _q(
        'Sagittarius A* adalah...',
        [
          'lubang hitam supermasif di pusat Bima Sakti',
          'planet di tata surya',
          'komet',
          'satelit Mars',
        ],
        0,
        'Sagittarius A* berada di pusat galaksi kita.',
      ),
    ],
  ),
];

Quiz? quizForLesson(String lessonId) {
  for (final quiz in quizzes) {
    if (quiz.lessonId == lessonId) return quiz;
  }
  return null;
}
