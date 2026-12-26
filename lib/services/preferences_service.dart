import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferensi aplikasi sekaligus sumber perubahan yang diamati semua layar.
/// Setiap perubahan memanggil [notifyListeners] agar UI tersinkron.
class PreferencesService extends ChangeNotifier {
  static const premiumKey = 'ocin_is_premium';
  static const chatCountKey = 'ocin_chat_count';
  static const chatDateKey = 'ocin_chat_date';
  static const lastLessonKey = 'ocin_last_lesson_id';
  static const completedLessonsKey = 'ocin_completed_lessons';
  static const userNameKey = 'ocin_user_name';
  static const profilePhotoKey = 'ocin_profile_photo_path';
  static const textScaleKey = 'ocin_text_scale';
  static const reviewUnlockKey = 'ocin_review_unlock_applied';
  static const quizScoresKey = 'ocin_quiz_best_scores';
  static const quizXpKey = 'ocin_quiz_xp';
  static const quizStreakKey = 'ocin_quiz_streak';
  static const quizLastPlayedKey = 'ocin_quiz_last_played';
  static const quizPerfectKey = 'ocin_quiz_perfect_lessons';
  static const starBalanceKey = 'ocin_star_balance';
  static const freeDailyChatLimit = 20;

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  SharedPreferences get storage => _prefs;

  static Future<PreferencesService> load() async {
    return PreferencesService(await SharedPreferences.getInstance());
  }

  bool get isPremium => _prefs.getBool(premiumKey) ?? false;

  Future<void> setPremium(bool value) async {
    await _prefs.setBool(premiumKey, value);
    notifyListeners();
  }

  /// Membuka semua fitur premium satu kali untuk sesi peninjauan.
  /// Setelah itu pengguna bebas mematikan/menyalakannya di Pengaturan.
  Future<void> applyReviewUnlockOnce() async {
    if (_prefs.getBool(reviewUnlockKey) ?? false) return;
    await _prefs.setBool(premiumKey, true);
    await _prefs.setBool(reviewUnlockKey, true);
    notifyListeners();
  }

  static String dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String get _today => dateKey(DateTime.now());

  int get _usedToday {
    if (_prefs.getString(chatDateKey) != _today) return 0;
    return _prefs.getInt(chatCountKey) ?? 0;
  }

  int get remainingChats {
    if (isPremium) return -1;
    final left = freeDailyChatLimit - _usedToday;
    return left < 0 ? 0 : left;
  }

  bool get canChat => isPremium || remainingChats > 0;

  Future<void> registerChat() async {
    if (isPremium) return;
    await _prefs.setString(chatDateKey, _today);
    await _prefs.setInt(chatCountKey, _usedToday + 1);
    notifyListeners();
  }

  // Nama sapaan di beranda. Kosong berarti memakai sapaan default.
  String? get savedUserName {
    final name = _prefs.getString(userNameKey)?.trim();
    return (name == null || name.isEmpty) ? null : name;
  }

  String get userName => savedUserName ?? 'teman';

  String? get profilePhotoPath {
    final path = _prefs.getString(profilePhotoKey)?.trim();
    if (path == null || path.isEmpty) return null;
    return path;
  }

  Future<void> setProfilePhotoPath(String? path) async {
    final trimmed = path?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      await _prefs.remove(profilePhotoKey);
    } else {
      await _prefs.setString(profilePhotoKey, trimmed);
    }
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      await _prefs.remove(userNameKey);
    } else {
      await _prefs.setString(userNameKey, trimmed);
    }
    notifyListeners();
  }

  // Ukuran teks global di halaman Pengaturan.
  double get textScale =>
      (_prefs.getDouble(textScaleKey) ?? 1.0).clamp(0.9, 1.2).toDouble();

  Future<void> setTextScale(double value) async {
    await _prefs.setDouble(textScaleKey, value.clamp(0.9, 1.2).toDouble());
    notifyListeners();
  }

  Future<void> resetChatQuota() async {
    await _prefs.remove(chatCountKey);
    await _prefs.remove(chatDateKey);
    notifyListeners();
  }

  // Pelajaran terakhir dipakai tombol "Lanjutkan pelajaran".
  String? get lastLessonId => _prefs.getString(lastLessonKey);

  Future<void> setLastLesson(String id) async {
    await _prefs.setString(lastLessonKey, id);
    notifyListeners();
  }

  // Daftar materi selesai dipakai kartu progress belajar.
  List<String> get completedLessonIds =>
      _prefs.getStringList(completedLessonsKey) ?? const <String>[];

  bool isLessonCompleted(String id) => completedLessonIds.contains(id);

  int get completedLessonCount => completedLessonIds.length;

  Future<void> markLessonCompleted(String id) async {
    final ids = <String>{...completedLessonIds, id}.toList();
    await _prefs.setStringList(completedLessonsKey, ids);
    notifyListeners();
  }

  // Kuis per materi: skor terbaik, XP, dan streak harian.
  Map<String, int> get quizBestScores {
    final raw = _prefs.getString(quizScoresKey);
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return <String, int>{
        for (final entry in decoded.entries)
          entry.key: (entry.value as num).round(),
      };
    } catch (_) {
      return <String, int>{};
    }
  }

  int quizBestScore(String lessonId) => quizBestScores[lessonId] ?? 0;

  bool hasQuizScore(String lessonId) => quizBestScores.containsKey(lessonId);

  int get quizCompletedCount => quizBestScores.length;

  int get quizXp => _prefs.getInt(quizXpKey) ?? 0;

  // Saldo bintang yang bisa ditukar di Shop.
  int get starBalance {
    final value = _prefs.getInt(starBalanceKey) ?? 0;
    return value < 0 ? 0 : value;
  }

  Future<void> addStars(int amount) async {
    if (amount <= 0) return;
    await _prefs.setInt(starBalanceKey, starBalance + amount);
    notifyListeners();
  }

  Future<bool> spendStars(int amount) async {
    if (amount <= 0) return true;
    if (starBalance < amount) return false;
    await _prefs.setInt(starBalanceKey, starBalance - amount);
    notifyListeners();
    return true;
  }

  int get quizStreak => _prefs.getInt(quizStreakKey) ?? 0;

  List<String> get perfectQuizIds =>
      _prefs.getStringList(quizPerfectKey) ?? const <String>[];

  bool isPerfectQuiz(String lessonId) => perfectQuizIds.contains(lessonId);

  int get perfectQuizCount => perfectQuizIds.length;

  Future<int> _updateQuizStreak() async {
    final today = _today;
    final last = _prefs.getString(quizLastPlayedKey);
    if (last == today) return quizStreak;

    final yesterday = dateKey(DateTime.now().subtract(const Duration(days: 1)));
    final streak = last == yesterday ? quizStreak + 1 : 1;
    await _prefs.setInt(quizStreakKey, streak);
    await _prefs.setString(quizLastPlayedKey, today);
    return streak;
  }

  /// Simpan hasil kuis dan kembalikan XP yang diperoleh pada percobaan ini.
  /// Skor terbaik dipertahankan; XP tetap diberikan setiap kali berlatih.
  Future<int> recordQuizResult({
    required String lessonId,
    required int correct,
    required int total,
  }) async {
    if (total <= 0) return 0;

    final score = (correct * 100 / total).round();
    final scores = quizBestScores;
    final previous = scores[lessonId] ?? 0;
    scores[lessonId] = previous > score ? previous : score;
    await _prefs.setString(quizScoresKey, jsonEncode(scores));

    if (correct == total && !isPerfectQuiz(lessonId)) {
      await _prefs.setStringList(
        quizPerfectKey,
        <String>{...perfectQuizIds, lessonId}.toList(),
      );
    }

    await _updateQuizStreak();

    final xp =
        correct * 10 +
        (correct == total ? 20 : 0) +
        (score > previous ? 10 : 0);
    await _prefs.setInt(quizXpKey, quizXp + xp);
    notifyListeners();
    return xp;
  }

  Future<void> resetDemo() async {
    await _prefs.remove(premiumKey);
    await _prefs.remove(chatCountKey);
    await _prefs.remove(chatDateKey);
    await _prefs.remove(lastLessonKey);
    await _prefs.remove(completedLessonsKey);
    await _prefs.remove(userNameKey);
    await _prefs.remove(profilePhotoKey);
    await _prefs.remove(textScaleKey);
    await _prefs.remove(quizScoresKey);
    await _prefs.remove(quizXpKey);
    await _prefs.remove(quizStreakKey);
    await _prefs.remove(quizLastPlayedKey);
    await _prefs.remove(quizPerfectKey);
    await _prefs.remove(starBalanceKey);
    notifyListeners();
  }
}
