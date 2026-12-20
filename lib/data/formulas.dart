import '../models/lesson.dart';

class FormulaStep {
  final String title;
  final String detail;

  const FormulaStep({required this.title, required this.detail});
}

class PhysicsFormula {
  final String id;
  final String title;
  final String icon;
  final String formula;
  final String description;
  final Map<String, String> variables;
  final List<FormulaStep> steps;
  final String example;
  final LessonSource source;
  final bool premium;

  const PhysicsFormula({
    required this.id,
    required this.title,
    required this.icon,
    required this.formula,
    required this.description,
    required this.variables,
    required this.steps,
    required this.example,
    required this.source,
    this.premium = false,
  });
}

const _kepler = LessonSource(
  label: 'NASA — Kepler’s Laws',
  url: 'https://science.nasa.gov/solar-system/keplers-laws/',
);
const _pdg = LessonSource(
  label: 'Particle Data Group — Physical Constants',
  url: 'https://pdg.lbl.gov/2024/reviews/rpp2024-rev-phys-constants.pdf',
);
const _nasaSun = LessonSource(
  label: 'NASA — Sun',
  url: 'https://science.nasa.gov/sun/',
);
const _esaGaia = LessonSource(
  label: 'ESA — Gaia Mission',
  url: 'https://www.esa.int/Science_Exploration/Space_Science/Gaia',
);

const List<PhysicsFormula> formulas = [
  PhysicsFormula(
    id: 'gravitasi',
    title: 'Hukum Gravitasi Newton',
    icon: '🧲',
    formula: 'F = G · m₁ · m₂ / r²',
    description: 'Gaya tarik antara dua benda sebanding dengan hasil kali massanya dan berbanding terbalik dengan kuadrat jaraknya.',
    variables: {
      'F': 'gaya gravitasi (N)',
      'G': 'konstanta gravitasi ≈ 6,674 × 10⁻¹¹ N·m²/kg²',
      'm₁, m₂': 'massa kedua benda (kg)',
      'r': 'jarak antara pusat kedua benda (m)',
    },
    steps: [
      FormulaStep(
        title: '1. Tentukan massa',
        detail: 'Tulis massa kedua benda dalam kilogram.',
      ),
      FormulaStep(
        title: '2. Ukur jarak',
        detail: 'Jarak diukur dari pusat massa, bukan dari permukaan.',
      ),
      FormulaStep(
        title: '3. Masukkan ke rumus',
        detail: 'Kalikan massa, lalu bagi dengan r² dan kalikan G.',
      ),
      FormulaStep(
        title: '4. Cek satuan',
        detail: 'Hasil akhir harus dalam newton (N).',
      ),
    ],
    example: 'Dua benda 1.000 kg berjarak 2 m: F ≈ 6,674 × 10⁻¹¹ × 10⁶ / 4 ≈ 1,67 × 10⁻⁵ N — sangat kecil.',
    source: _pdg,
  ),
  PhysicsFormula(
    id: 'kepler3',
    title: 'Hukum Kepler III',
    icon: '🪐',
    formula: 'T² ∝ a³  →  T² = (4π² / GM) · a³',
    description: 'Kuadrat waktu orbit berbanding lurus dengan pangkat tiga sumbu semi-mayor orbit. Bentuk penuhnya memakai massa benda pusat.',
    variables: {
      'T': 'periode orbit (s)',
      'a': 'sumbu semi-mayor / jarak rata-rata (m)',
      'G': 'konstanta gravitasi',
      'M': 'massa benda pusat (kg)',
    },
    steps: [
      FormulaStep(
        title: '1. Pilih sistem',
        detail:
            'Misalnya planet mengorbit Matahari atau satelit mengorbit Bumi.',
      ),
      FormulaStep(
        title: '2. Tentukan a',
        detail: 'Untuk orbit lingkaran, a ≈ jari-jari orbit.',
      ),
      FormulaStep(title: '3. Hitung T', detail: 'Gunakan T = 2π √(a³/GM).'),
      FormulaStep(
        title: '4. Bandingkan',
        detail: 'Bandingkan dengan periode planet lain untuk memeriksa konsistensi.',
      ),
    ],
    example:
        'Bumi: a ≈ 1,496 × 10¹¹ m dan M = massa Matahari → T ≈ 365,25 hari.',
    source: _kepler,
  ),
  PhysicsFormula(
    id: 'kecepatan-lepas',
    title: 'Kecepatan Lepas',
    icon: '🚀',
    formula: 'v = √(2GM / R)',
    description: 'Kecepatan minimum agar sebuah benda bisa lepas dari gravitasi sebuah planet tanpa didorong lagi.',
    variables: {
      'v': 'kecepatan lepas (m/s)',
      'G': 'konstanta gravitasi',
      'M': 'massa planet (kg)',
      'R': 'jari-jari planet (m)',
    },
    steps: [
      FormulaStep(
        title: '1. Cari massa & jari-jari',
        detail: 'Gunakan data planet dari sumber resmi.',
      ),
      FormulaStep(
        title: '2. Hitung 2GM/R',
        detail: 'Perhatikan satuan harus konsisten (SI).',
      ),
      FormulaStep(
        title: '3. Akar kuadrat',
        detail: 'Hasilnya adalah kecepatan lepas di permukaan.',
      ),
    ],
    example: 'Bumi: M ≈ 5,97 × 10²⁴ kg, R ≈ 6,37 × 10⁶ m → v ≈ 11,2 km/s.',
    source: _pdg,
  ),
  PhysicsFormula(
    id: 'stefan-boltzmann',
    title: 'Hukum Stefan–Boltzmann',
    icon: '☀️',
    formula: 'L = 4πR²σT⁴',
    description: 'Luminositas bintang bergantung pada luas permukaannya dan pangkat empat suhunya.',
    variables: {
      'L': 'luminositas / daya yang dipancarkan (W)',
      'R': 'jari-jari bintang (m)',
      'σ': 'konstanta Stefan–Boltzmann ≈ 5,67 × 10⁻⁸ W·m⁻²·K⁻⁴',
      'T': 'suhu permukaan (K)',
    },
    steps: [
      FormulaStep(title: '1. Ubah suhu ke Kelvin', detail: 'K = °C + 273,15.'),
      FormulaStep(
        title: '2. Hitung luas permukaan',
        detail: 'Luas bola = 4πR².',
      ),
      FormulaStep(
        title: '3. Naikkan T ke pangkat empat',
        detail: 'Bagian ini membuat suhu sangat berpengaruh.',
      ),
      FormulaStep(
        title: '4. Kalikan semua',
        detail: 'Hasilnya luminositas dalam watt.',
      ),
    ],
    example: 'Bintang dengan suhu dua kali Matahari memancarkan 16 kali lebih banyak energi per luas yang sama.',
    source: _nasaSun,
  ),
  PhysicsFormula(
    id: 'wien',
    title: 'Hukum Pergeseran Wien',
    icon: '🌈',
    formula: 'λmax · T = b',
    description: 'Makin panas sebuah benda, makin pendek panjang gelombang cahaya yang paling terang dipancarkannya.',
    variables: {
      'λmax': 'panjang gelombang puncak (m)',
      'T': 'suhu permukaan (K)',
      'b': 'konstanta Wien ≈ 2,898 × 10⁻³ m·K',
    },
    steps: [
      FormulaStep(
        title: '1. Amati warna',
        detail: 'Bintang biru lebih panas daripada bintang merah.',
      ),
      FormulaStep(
        title: '2. Ukur puncak spektrum',
        detail: 'Gunakan spektrometer.',
      ),
      FormulaStep(title: '3. Hitung suhu', detail: 'T = b / λmax.'),
    ],
    example: 'Matahari (≈ 5.778 K) memancarkan cahaya paling kuat di sekitar 500 nm — hijau kekuningan.',
    source: _nasaSun,
  ),
  PhysicsFormula(
    id: 'parallax',
    title: 'Paralaks Bintang',
    icon: '📐',
    formula: 'd = 1 / p',
    description: 'Jarak bintang bisa diukur dari pergeseran posisinya saat Bumi berada di sisi berlawanan orbitnya.',
    variables: {
      'd': 'jarak bintang (parsec)',
      'p': 'paralaks (detik busur / arcsec)',
    },
    steps: [
      FormulaStep(
        title: '1. Amati dua kali',
        detail: 'Foto bintang dengan selang 6 bulan.',
      ),
      FormulaStep(
        title: '2. Ukur pergeseran',
        detail: 'Pergeseran sudut dibagi dua untuk mendapat paralaks.',
      ),
      FormulaStep(
        title: '3. Hitung jarak',
        detail: 'Jarak dalam parsec = 1 dibagi paralaks dalam arcsec.',
      ),
    ],
    example: 'Bintang dengan paralaks 0,5 arcsec berjarak 2 parsec, atau sekitar 6,5 tahun cahaya.',
    source: _esaGaia,
  ),
  PhysicsFormula(
    id: 'emc2',
    title: 'E = mc²',
    icon: '⚡',
    formula: 'E = m · c²',
    description: 'Massa dan energi adalah dua bentuk hal yang sama. Perubahan massa kecil dapat menghasilkan energi sangat besar.',
    variables: {
      'E': 'energi (J)',
      'm': 'massa yang berubah (kg)',
      'c': 'kecepatan cahaya ≈ 3 × 10⁸ m/s',
    },
    steps: [
      FormulaStep(
        title: '1. Tentukan selisih massa',
        detail: 'Dalam fusi, massa produk sedikit lebih kecil dari massa awal.',
      ),
      FormulaStep(
        title: '2. Kuadratkan c',
        detail: 'c² ≈ 9 × 10¹⁶ m²/s² — angka yang sangat besar.',
      ),
      FormulaStep(
        title: '3. Kalikan',
        detail: 'Hasilnya energi yang dilepaskan.',
      ),
    ],
    example: 'Matahari mengubah jutaan ton massa menjadi energi setiap detik melalui fusi.',
    source: _nasaSun,
    premium: true,
  ),
];
